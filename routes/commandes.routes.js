import express from 'express';
import { body, validationResult } from 'express-validator';
import pool from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

// IMPORTANT: Cette route doit être AVANT la route GET /:id
// Route pour obtenir les statistiques des commandes
router.get('/stats', async (req, res, next) => {
  try {
    // Total des commandes
    const [totalResult] = await pool.query(
      'SELECT COUNT(*) as total FROM commandes'
    );

    // Commandes par statut
    const [statutResult] = await pool.query(
      'SELECT statut, COUNT(*) as count FROM commandes GROUP BY statut'
    );

    // Montant total des commandes
    const [montantResult] = await pool.query(
      'SELECT SUM(montant) as total FROM commandes'
    );

    // Montant total des commandes livrées
    const [montantLivreesResult] = await pool.query(
      'SELECT SUM(montant) as total FROM commandes WHERE statut = "Livrée"'
    );

    // Nombre de commandes livrées
    const [nbLivreesResult] = await pool.query(
      'SELECT COUNT(*) as total FROM commandes WHERE statut = "Livrée"'
    );

    // Commandes par institution
    const [institutionResult] = await pool.query(
      'SELECT institution, COUNT(*) as count, SUM(montant) as total_montant FROM commandes GROUP BY institution'
    );

    // Commandes par priorité
    const [prioriteResult] = await pool.query(
      'SELECT priorite, COUNT(*) as count FROM commandes GROUP BY priorite'
    );

    // Dernières commandes (5 dernières)
    const [dernieresCommandes] = await pool.query(
      'SELECT * FROM commandes ORDER BY date_commande DESC LIMIT 5'
    );

    res.json({
      data: {
        total_commandes: totalResult[0].total,
        par_statut: statutResult,
        montant_total: montantResult[0].total || 0,
        montant_livrees: montantLivreesResult[0].total || 0,
        nombre_livrees: nbLivreesResult[0].total || 0,
        par_institution: institutionResult,
        par_priorite: prioriteResult,
        dernieres_commandes: dernieresCommandes
      }
    });
  } catch (error) {
    next(error);
  }
});

// Route pour obtenir toutes les commandes avec filtres
router.get('/', async (req, res, next) => {
  try {
    const { statut, institution, priorite } = req.query;
    let query = 'SELECT * FROM commandes WHERE 1=1';
    const params = [];

    if (statut) {
      query += ' AND statut = ?';
      params.push(statut);
    }
    if (institution) {
      query += ' AND institution = ?';
      params.push(institution);
    }
    if (priorite) {
      query += ' AND priorite = ?';
      params.push(priorite);
    }

    query += ' ORDER BY date_commande DESC';

    const [commandes] = await pool.query(query, params);
    res.json({ data: commandes });
  } catch (error) {
    next(error);
  }
});

// Route pour obtenir une commande par ID
router.get('/:id', async (req, res, next) => {
  try {
    const [commandes] = await pool.query(
      'SELECT * FROM commandes WHERE id = ?',
      [req.params.id]
    );

    if (commandes.length === 0) {
      return res.status(404).json({ message: 'Commande non trouvée' });
    }

    res.json({ data: commandes[0] });
  } catch (error) {
    next(error);
  }
});

// Route POST pour créer une commande
router.post('/',
  [
    body('institution').notEmpty().trim().withMessage('Institution requise'),
    body('article').notEmpty().trim().withMessage('Article requis'),
    body('quantite').isFloat({ min: 0.01 }).withMessage('Quantité invalide (doit être supérieure à 0)'),
    body('montant').isFloat({ min: 0 }).withMessage('Montant invalide'),
    body('priorite').isIn(['Basse', 'Normale', 'Haute', 'Urgente']).withMessage('Priorité invalide'),
    body('date_livraison_prevue').optional().isDate().withMessage('Date de livraison invalide'),
    body('prix_unitaire').optional().isFloat({ min: 0 }).withMessage('Prix unitaire invalide')
  ],
  async (req, res, next) => {
    const connection = await pool.getConnection();
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      await connection.beginTransaction();

      const { 
        institution, 
        article, 
        quantite, 
        montant, 
        priorite, 
        date_livraison_prevue,
        prix_unitaire 
      } = req.body;

      // Calculer le prix unitaire si non fourni
      const prixUnitaireCalcule = prix_unitaire || (montant / quantite);

      const year = new Date().getFullYear();
      const [countResult] = await connection.query(
        'SELECT COUNT(*) as count FROM commandes WHERE YEAR(date_commande) = ?',
        [year]
      );
      const numero = `CMD-${year}-${String(countResult[0].count + 1).padStart(4, '0')}`;

      // Vérifier si la colonne prix_unitaire existe
      const [columns] = await connection.query(
        "SHOW COLUMNS FROM commandes LIKE 'prix_unitaire'"
      );

      let insertQuery, insertParams;
      
      if (columns.length > 0) {
        // La colonne prix_unitaire existe
        insertQuery = `
          INSERT INTO commandes 
          (numero, institution, article, quantite, prix_unitaire, montant, statut, priorite, date_livraison_prevue)
          VALUES (?, ?, ?, ?, ?, ?, 'En attente', ?, ?)
        `;
        insertParams = [
          numero, 
          institution, 
          article, 
          quantite, 
          prixUnitaireCalcule,
          montant, 
          priorite, 
          date_livraison_prevue || null
        ];
      } else {
        // La colonne prix_unitaire n'existe pas encore
        insertQuery = `
          INSERT INTO commandes 
          (numero, institution, article, quantite, montant, statut, priorite, date_livraison_prevue)
          VALUES (?, ?, ?, ?, ?, 'En attente', ?, ?)
        `;
        insertParams = [
          numero, 
          institution, 
          article, 
          quantite, 
          montant, 
          priorite, 
          date_livraison_prevue || null
        ];
      }

      const [result] = await connection.query(insertQuery, insertParams);

      await connection.query(
        `INSERT INTO historique 
         (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, role, montant, details)
         VALUES (?, 'commande', 'commandes', ?, ?, ?, ?, ?, ?)`,
        [
          'Création de commande',
          result.insertId,
          req.user.id,
          req.user.nom_complet,
          req.user.role,
          montant,
          JSON.stringify({ 
            numero, 
            institution, 
            article, 
            quantite,
            prix_unitaire: prixUnitaireCalcule,
            montant
          })
        ]
      );

      await connection.commit();

      res.status(201).json({
        message: 'Commande créée avec succès',
        id: result.insertId,
        numero
      });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }
);

// Route PUT pour mettre à jour une commande
router.put('/:id',
  [
    body('statut').optional().isIn(['En attente', 'En production', 'Livrée', 'Annulée']),
    body('priorite').optional().isIn(['Basse', 'Normale', 'Haute', 'Urgente']),
    body('quantite').optional().isFloat({ min: 0.01 }),
    body('montant').optional().isFloat({ min: 0 }),
    body('prix_unitaire').optional().isFloat({ min: 0 }),
    body('date_livraison_prevue').optional().isDate()
  ],
  async (req, res, next) => {
    const connection = await pool.getConnection();
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      await connection.beginTransaction();

      const [commande] = await connection.query('SELECT * FROM commandes WHERE id = ?', [req.params.id]);
      if (commande.length === 0) {
        await connection.rollback();
        return res.status(404).json({ message: 'Commande non trouvée' });
      }

      const oldCommande = commande[0];
      const newStatut = req.body.statut;

      // Si la commande passe à "Livrée", mettre à jour le stock automatiquement
      if (newStatut === 'Livrée' && oldCommande.statut !== 'Livrée') {
        const [articles] = await connection.query(
          'SELECT id FROM articles WHERE nom = ? AND institution = ? LIMIT 1',
          [oldCommande.article, oldCommande.institution]
        );

        if (articles.length > 0) {
          const articleId = articles[0].id;
          await connection.query(
            'UPDATE articles SET quantite = quantite + ? WHERE id = ?',
            [oldCommande.quantite, articleId]
          );

          await connection.query(
            `INSERT INTO mouvements (type, article_id, quantite, source_destination, reference, utilisateur_id)
             VALUES ('Entrée Externe', ?, ?, ?, ?, ?)`,
            [
              articleId,
              oldCommande.quantite,
              `Livraison commande - ${oldCommande.institution}`,
              oldCommande.numero,
              req.user.id
            ]
          );

          await connection.query(
            `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, role, montant, details)
             VALUES (?, 'mouvement', 'mouvements', ?, ?, ?, ?, ?, ?)`,
            [
              'Livraison commande - Mise à jour stock automatique',
              articleId,
              req.user.id,
              req.user.nom_complet,
              req.user.role,
              oldCommande.montant,
              JSON.stringify({ 
                commande_numero: oldCommande.numero, 
                article: oldCommande.article, 
                quantite: oldCommande.quantite,
                montant: oldCommande.montant
              })
            ]
          );
        }
      }

      const updates = [];
      const params = [];
      const allowedFields = ['statut', 'priorite', 'quantite', 'montant', 'prix_unitaire', 'date_livraison_prevue', 'institution', 'article'];

      Object.keys(req.body).forEach(key => {
        if (req.body[key] !== undefined && allowedFields.includes(key)) {
          updates.push(`${key} = ?`);
          params.push(req.body[key]);
        }
      });

      if (updates.length === 0) {
        await connection.rollback();
        return res.status(400).json({ message: 'Aucune modification à apporter' });
      }

      params.push(req.params.id);

      await connection.query(
        `UPDATE commandes SET ${updates.join(', ')}, updated_at = NOW() WHERE id = ?`,
        params
      );

      await connection.query(
        `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, role, details)
         VALUES (?, 'commande', 'commandes', ?, ?, ?, ?, ?)`,
        [
          'Modification de commande',
          req.params.id,
          req.user.id,
          req.user.nom_complet,
          req.user.role,
          JSON.stringify({ modifications: req.body, ancien_statut: oldCommande.statut })
        ]
      );

      await connection.commit();

      res.json({ message: 'Commande mise à jour avec succès' });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }
);

// Route DELETE pour supprimer une commande
router.delete('/:id', async (req, res, next) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const [commande] = await connection.query(
      'SELECT * FROM commandes WHERE id = ?',
      [req.params.id]
    );

    if (commande.length === 0) {
      await connection.rollback();
      return res.status(404).json({ message: 'Commande non trouvée' });
    }

    await connection.query('DELETE FROM commandes WHERE id = ?', [req.params.id]);

    await connection.query(
      `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, role, details)
       VALUES (?, 'commande', 'commandes', ?, ?, ?, ?, ?)`,
      [
        'Suppression de commande',
        req.params.id,
        req.user.id,
        req.user.nom_complet,
        req.user.role,
        JSON.stringify({ commande_supprimee: commande[0] })
      ]
    );

    await connection.commit();

    res.json({ message: 'Commande supprimée avec succès' });
  } catch (error) {
    await connection.rollback();
    next(error);
  } finally {
    connection.release();
  }
});

export default router;