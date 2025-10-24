import express from 'express';
import { body, validationResult } from 'express-validator';
import pool from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', async (req, res, next) => {
  try {
    const { type, categorie, institution, statut, search, page = 1, limit = 50 } = req.query;
    let query = 'SELECT * FROM articles WHERE 1=1';
    const params = [];

    if (type) {
      query += ' AND type = ?';
      params.push(type);
    }
    if (categorie) {
      query += ' AND categorie = ?';
      params.push(categorie);
    }
    if (institution) {
      query += ' AND institution = ?';
      params.push(institution);
    }
    if (statut) {
      query += ' AND statut = ?';
      params.push(statut);
    }
    if (search) {
      query += ' AND (nom LIKE ? OR categorie LIKE ? OR institution LIKE ?)';
      const searchTerm = `%${search}%`;
      params.push(searchTerm, searchTerm, searchTerm);
    }

    query += ' ORDER BY created_at DESC';

    const offset = (parseInt(page) - 1) * parseInt(limit);
    query += ' LIMIT ? OFFSET ?';
    params.push(parseInt(limit), offset);

    const [articles] = await pool.query(query, params);

    const [countResult] = await pool.query(
      'SELECT COUNT(*) as total FROM articles WHERE 1=1' +
      (type ? ' AND type = ?' : '') +
      (categorie ? ' AND categorie = ?' : '') +
      (institution ? ' AND institution = ?' : '') +
      (statut ? ' AND statut = ?' : '') +
      (search ? ' AND (nom LIKE ? OR categorie LIKE ? OR institution LIKE ?)' : ''),
      params.slice(0, -2)
    );

    res.json({
      data: articles,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: countResult[0].total,
        pages: Math.ceil(countResult[0].total / parseInt(limit))
      }
    });
  } catch (error) {
    next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const [articles] = await pool.query('SELECT * FROM articles WHERE id = ?', [req.params.id]);

    if (articles.length === 0) {
      return res.status(404).json({ message: 'Article non trouvé' });
    }

    res.json(articles[0]);
  } catch (error) {
    next(error);
  }
});

router.post('/',
  [
    body('nom').notEmpty().trim().withMessage('Nom requis'),
    body('categorie').notEmpty().trim().withMessage('Catégorie requise'),
    body('institution').notEmpty().trim().withMessage('Institution requise'),
    body('quantite').isFloat({ min: 0 }).withMessage('Quantité invalide (doit être un nombre positif)'),
    body('unite_mesure').notEmpty().trim().withMessage('Unité de mesure requise'),
    body('emplacement').notEmpty().trim().withMessage('Emplacement requis'),
    body('etagere').notEmpty().trim().withMessage('Étagère requise'),
    body('type').isIn(['matiere_premiere', 'uniforme_fini']).withMessage('Type invalide'),
    body('seuil_alerte').optional().isFloat({ min: 0 }).withMessage('Seuil d\'alerte invalide')
  ],
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const { nom, categorie, institution, quantite, unite_mesure, emplacement, etagere, type, seuil_alerte } = req.body;

      const [existing] = await pool.query(
        'SELECT id FROM articles WHERE nom = ? AND institution = ? AND type = ?',
        [nom, institution, type]
      );

      if (existing.length > 0) {
        return res.status(400).json({
          message: 'Un article avec ce nom existe déjà pour cette institution'
        });
      }

      const seuilAlerteValue = seuil_alerte || 50;
      const statut = quantite < seuilAlerteValue ? 'Faible' : 'Normal';

      const [result] = await pool.query(
        `INSERT INTO articles (nom, categorie, institution, quantite, unite_mesure, emplacement, etagere, statut, type)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [nom, categorie, institution, quantite, unite_mesure, emplacement, etagere, statut, type]
      );

      res.status(201).json({
        message: 'Article créé avec succès',
        id: result.insertId
      });
    } catch (error) {
      if (error.code === 'ER_DUP_ENTRY') {
        return res.status(400).json({ message: 'Cet article existe déjà' });
      }
      next(error);
    }
  }
);

router.put('/:id',
  [
    body('nom').optional().trim().notEmpty(),
    body('categorie').optional().trim().notEmpty(),
    body('quantite').optional().isFloat({ min: 0 }),
    body('unite_mesure').optional().trim().notEmpty(),
    body('type').optional().isIn(['matiere_premiere', 'uniforme_fini']),
    body('seuil_alerte').optional().isFloat({ min: 0 })
  ],
  async (req, res, next) => {
    try {
      const errors = validationResult(req);
      if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
      }

      const [article] = await pool.query('SELECT * FROM articles WHERE id = ?', [req.params.id]);
      if (article.length === 0) {
        return res.status(404).json({ message: 'Article non trouvé' });
      }

      const updates = [];
      const params = [];
      const allowedFields = ['nom', 'categorie', 'institution', 'quantite', 'unite_mesure', 'emplacement', 'etagere', 'statut', 'type'];

      Object.keys(req.body).forEach(key => {
        if (req.body[key] !== undefined && allowedFields.includes(key)) {
          updates.push(`${key} = ?`);
          params.push(req.body[key]);
        }
      });

      if (req.body.quantite !== undefined) {
        const seuilAlerte = req.body.seuil_alerte || 50;
        const statut = req.body.quantite < seuilAlerte ? 'Faible' : 'Normal';
        if (!updates.includes('statut = ?')) {
          updates.push('statut = ?');
          params.push(statut);
        }
      }

      if (updates.length === 0) {
        return res.status(400).json({ message: 'Aucune modification à apporter' });
      }

      params.push(req.params.id);

      await pool.query(
        `UPDATE articles SET ${updates.join(', ')}, updated_at = NOW() WHERE id = ?`,
        params
      );

      res.json({ message: 'Article mis à jour avec succès' });
    } catch (error) {
      next(error);
    }
  }
);

router.delete('/:id', async (req, res, next) => {
  try {
    await pool.query('DELETE FROM articles WHERE id = ?', [req.params.id]);
    res.json({ message: 'Article supprimé avec succès' });
  } catch (error) {
    next(error);
  }
});

export default router;
