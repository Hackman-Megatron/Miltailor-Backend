import express from 'express';
import { body, validationResult } from 'express-validator';
import pool from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', async (req, res, next) => {
  try {
    const { type, article_id, utilisateur_id, start_date, end_date } = req.query;
    let query = `
      SELECT
        m.*,
        a.nom as article_nom,
        u.nom_complet as utilisateur_nom
      FROM mouvements m
      LEFT JOIN articles a ON m.article_id = a.id
      LEFT JOIN users u ON m.utilisateur_id = u.id
      WHERE 1=1
    `;
    const params = [];

    if (type) {
      query += ' AND m.type = ?';
      params.push(type);
    }
    if (article_id) {
      query += ' AND m.article_id = ?';
      params.push(article_id);
    }
    if (utilisateur_id) {
      query += ' AND m.utilisateur_id = ?';
      params.push(utilisateur_id);
    }
    if (start_date) {
      query += ' AND m.date >= ?';
      params.push(start_date);
    }
    if (end_date) {
      query += ' AND m.date <= ?';
      params.push(end_date);
    }

    query += ' ORDER BY m.date DESC';

    const [mouvements] = await pool.query(query, params);
    res.json(mouvements);
  } catch (error) {
    next(error);
  }
});

router.get('/stats', async (req, res, next) => {
  try {
    const [stats] = await pool.query(`
      SELECT
        type,
        COUNT(*) as count,
        SUM(quantite) as total_quantite
      FROM mouvements
      WHERE DATE_FORMAT(date, '%Y-%m') = DATE_FORMAT(NOW(), '%Y-%m')
      GROUP BY type
    `);

    res.json(stats);
  } catch (error) {
    next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const [mouvements] = await pool.query(`
      SELECT
        m.*,
        a.nom as article_nom,
        u.nom_complet as utilisateur_nom
      FROM mouvements m
      LEFT JOIN articles a ON m.article_id = a.id
      LEFT JOIN users u ON m.utilisateur_id = u.id
      WHERE m.id = ?
    `, [req.params.id]);

    if (mouvements.length === 0) {
      return res.status(404).json({ message: 'Mouvement non trouvé' });
    }

    res.json(mouvements[0]);
  } catch (error) {
    next(error);
  }
});

router.post('/',
  [
    body('type').isIn(['Entrée Externe', 'Entrée Interne', 'Sortie Externe', 'Sortie Interne']).withMessage('Type invalide'),
    body('article_id').notEmpty().withMessage('Article requis'),
    body('quantite').isFloat({ min: 0.01 }).withMessage('Quantité invalide'),
    body('source_destination').notEmpty().withMessage('Source/Destination requise')
  ],
  async (req, res, next) => {
    const connection = await pool.getConnection();

    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      await connection.beginTransaction();

      const { type, article_id, quantite, source_destination, reference, notes } = req.body;
      const utilisateur_id = req.user.id;

      const [articles] = await connection.query('SELECT quantite, nom FROM articles WHERE id = ?', [article_id]);

      if (articles.length === 0) {
        await connection.rollback();
        return res.status(404).json({ message: 'Article non trouvé' });
      }

      const currentQuantite = parseFloat(articles[0].quantite);
      const mouvementQuantite = parseFloat(quantite);
      let newQuantite = currentQuantite;

      if (type.includes('Entrée')) {
        newQuantite += mouvementQuantite;
      } else if (type.includes('Sortie')) {
        if (currentQuantite < mouvementQuantite) {
          await connection.rollback();
          return res.status(400).json({ message: 'Quantité insuffisante en stock' });
        }
        newQuantite -= mouvementQuantite;
      }

      await connection.query(
        'UPDATE articles SET quantite = ?, statut = ? WHERE id = ?',
        [newQuantite, newQuantite < 50 ? 'Faible' : 'Normal', article_id]
      );

      const [result] = await connection.query(
        `INSERT INTO mouvements (type, article_id, quantite, source_destination, reference, notes, utilisateur_id)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [type, article_id, mouvementQuantite, source_destination, reference || null, notes || null, utilisateur_id]
      );

      await connection.query(
        `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, details)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          `Mouvement de stock: ${type}`,
          'mouvement',
          'mouvements',
          result.insertId,
          utilisateur_id,
          req.user.nom_complet,
          `${type} de ${mouvementQuantite} unités pour ${articles[0].nom}`
        ]
      );

      await connection.commit();

      res.status(201).json({
        message: 'Mouvement enregistré avec succès',
        id: result.insertId
      });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }
);

router.put('/:id',
  [
    body('type').optional().isIn(['Entrée Externe', 'Entrée Interne', 'Sortie Externe', 'Sortie Interne']).withMessage('Type invalide'),
    body('article_id').optional().notEmpty().withMessage('Article requis'),
    body('quantite').optional().isFloat({ min: 0.01 }).withMessage('Quantité invalide'),
    body('source_destination').optional().notEmpty().withMessage('Source/Destination requise')
  ],
  async (req, res, next) => {
    const connection = await pool.getConnection();

    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      await connection.beginTransaction();

      const { id } = req.params;
      const { type, article_id, quantite, source_destination, reference, notes } = req.body;

      const [mouvements] = await connection.query(
        'SELECT * FROM mouvements WHERE id = ?',
        [id]
      );

      if (mouvements.length === 0) {
        await connection.rollback();
        return res.status(404).json({ message: 'Mouvement non trouvé' });
      }

      const oldMouvement = mouvements[0];

      const [oldArticles] = await connection.query(
        'SELECT quantite FROM articles WHERE id = ?',
        [oldMouvement.article_id]
      );

      if (oldArticles.length === 0) {
        await connection.rollback();
        return res.status(404).json({ message: 'Article original non trouvé' });
      }

      let currentQuantite = parseFloat(oldArticles[0].quantite);
      if (oldMouvement.type.includes('Entrée')) {
        currentQuantite -= parseFloat(oldMouvement.quantite);
      } else {
        currentQuantite += parseFloat(oldMouvement.quantite);
      }

      await connection.query(
        'UPDATE articles SET quantite = ?, statut = ? WHERE id = ?',
        [currentQuantite, currentQuantite < 50 ? 'Faible' : 'Normal', oldMouvement.article_id]
      );

      const newArticleId = article_id || oldMouvement.article_id;
      const [newArticles] = await connection.query(
        'SELECT quantite, nom FROM articles WHERE id = ?',
        [newArticleId]
      );

      if (newArticles.length === 0) {
        await connection.rollback();
        return res.status(404).json({ message: 'Nouvel article non trouvé' });
      }

      let newStockQuantite = parseFloat(newArticles[0].quantite);
      const newMouvementQuantite = quantite ? parseFloat(quantite) : parseFloat(oldMouvement.quantite);
      const newType = type || oldMouvement.type;

      if (newType.includes('Entrée')) {
        newStockQuantite += newMouvementQuantite;
      } else {
        if (newStockQuantite < newMouvementQuantite) {
          await connection.rollback();
          return res.status(400).json({ message: 'Quantité insuffisante en stock' });
        }
        newStockQuantite -= newMouvementQuantite;
      }

      await connection.query(
        'UPDATE articles SET quantite = ?, statut = ? WHERE id = ?',
        [newStockQuantite, newStockQuantite < 50 ? 'Faible' : 'Normal', newArticleId]
      );

      await connection.query(
        `UPDATE mouvements
         SET type = ?, article_id = ?, quantite = ?, source_destination = ?, reference = ?, notes = ?
         WHERE id = ?`,
        [
          newType,
          newArticleId,
          newMouvementQuantite,
          source_destination || oldMouvement.source_destination,
          reference !== undefined ? reference : oldMouvement.reference,
          notes !== undefined ? notes : oldMouvement.notes,
          id
        ]
      );

      await connection.query(
        `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, details)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          'Modification de mouvement',
          'mouvement',
          'mouvements',
          id,
          req.user.id,
          req.user.nom_complet,
          `Modification: ${newType} de ${newMouvementQuantite} unités pour ${newArticles[0].nom}`
        ]
      );

      await connection.commit();

      res.json({ message: 'Mouvement modifié avec succès' });
    } catch (error) {
      await connection.rollback();
      next(error);
    } finally {
      connection.release();
    }
  }
);

router.delete('/:id', async (req, res, next) => {
  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();

    const [mouvements] = await connection.query(
      'SELECT m.*, a.nom as article_nom FROM mouvements m LEFT JOIN articles a ON m.article_id = a.id WHERE m.id = ?',
      [req.params.id]
    );

    if (mouvements.length === 0) {
      await connection.rollback();
      return res.status(404).json({ message: 'Mouvement non trouvé' });
    }

    const mouvement = mouvements[0];

    const [articles] = await connection.query(
      'SELECT quantite FROM articles WHERE id = ?',
      [mouvement.article_id]
    );

    if (articles.length > 0) {
      let currentQuantite = parseFloat(articles[0].quantite);
      if (mouvement.type.includes('Entrée')) {
        currentQuantite -= parseFloat(mouvement.quantite);
      } else {
        currentQuantite += parseFloat(mouvement.quantite);
      }

      await connection.query(
        'UPDATE articles SET quantite = ?, statut = ? WHERE id = ?',
        [currentQuantite, currentQuantite < 50 ? 'Faible' : 'Normal', mouvement.article_id]
      );
    }

    await connection.query('DELETE FROM mouvements WHERE id = ?', [req.params.id]);

    await connection.query(
      `INSERT INTO historique (action, type_activite, table_concernee, record_id, utilisateur_id, utilisateur_nom, details)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        'Suppression de mouvement',
        'mouvement',
        'mouvements',
        req.params.id,
        req.user.id,
        req.user.nom_complet,
        `Suppression: ${mouvement.type} de ${mouvement.quantite} unités pour ${mouvement.article_nom}`
      ]
    );

    await connection.commit();

    res.json({ message: 'Mouvement supprimé avec succès' });
  } catch (error) {
    await connection.rollback();
    next(error);
  } finally {
    connection.release();
  }
});

export default router;
