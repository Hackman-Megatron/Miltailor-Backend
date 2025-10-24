import express from 'express';
import { query } from '../config/database.js';
import { authenticateToken, requireRole } from '../middleware/auth.js';

const router = express.Router();

router.use(authenticateToken);

router.get('/', async (req, res) => {
  try {
    const result = await query(
      'SELECT * FROM fournisseurs ORDER BY date_creation DESC'
    );
    res.json({ success: true, data: result });
  } catch (error) {
    console.error('Error fetching fournisseurs:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la récupération des fournisseurs'
    });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await query(
      'SELECT * FROM fournisseurs WHERE id = ?',
      [id]
    );

    if (result.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Fournisseur non trouvé'
      });
    }

    res.json({ success: true, data: result[0] });
  } catch (error) {
    console.error('Error fetching fournisseur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la récupération du fournisseur'
    });
  }
});

router.post('/', requireRole('Administrateur', 'Super Administrateur'), async (req, res) => {
  try {
    const { nom, email, telephone, adresse } = req.body;

    if (!nom || !email) {
      return res.status(400).json({
        success: false,
        message: 'Le nom et l\'email sont requis'
      });
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Email invalide'
      });
    }

    const existingFournisseur = await query(
      'SELECT id FROM fournisseurs WHERE email = ?',
      [email]
    );

    if (existingFournisseur.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Un fournisseur avec cet email existe déjà'
      });
    }

    const result = await query(
      'INSERT INTO fournisseurs (nom, email, telephone, adresse) VALUES (?, ?, ?, ?)',
      [nom, email, telephone || null, adresse || null]
    );

    const newFournisseur = await query(
      'SELECT * FROM fournisseurs WHERE id = ?',
      [result.insertId]
    );

    await query(
      'INSERT INTO historique (action, table_concernee, record_id, utilisateur_id, utilisateur_nom, details) VALUES (?, ?, ?, ?, ?, ?)',
      [
        'Création',
        'fournisseurs',
        result.insertId,
        req.user.id,
        req.user.nom_complet,
        `Création du fournisseur ${nom}`
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Fournisseur créé avec succès',
      data: newFournisseur[0]
    });
  } catch (error) {
    console.error('Error creating fournisseur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la création du fournisseur'
    });
  }
});

router.put('/:id', requireRole(['Administrateur', 'Super Administrateur']), async (req, res) => {
  try {
    const { id } = req.params;
    const { nom, email, telephone, adresse } = req.body;

    if (!nom || !email) {
      return res.status(400).json({
        success: false,
        message: 'Le nom et l\'email sont requis'
      });
    }

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Email invalide'
      });
    }

    const existingFournisseur = await query(
      'SELECT id FROM fournisseurs WHERE id = ?',
      [id]
    );

    if (existingFournisseur.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Fournisseur non trouvé'
      });
    }

    const emailCheck = await query(
      'SELECT id FROM fournisseurs WHERE email = ? AND id != ?',
      [email, id]
    );

    if (emailCheck.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Un autre fournisseur utilise déjà cet email'
      });
    }

    await query(
      'UPDATE fournisseurs SET nom = ?, email = ?, telephone = ?, adresse = ? WHERE id = ?',
      [nom, email, telephone || null, adresse || null, id]
    );

    const updatedFournisseur = await query(
      'SELECT * FROM fournisseurs WHERE id = ?',
      [id]
    );

    await query(
      'INSERT INTO historique (action, table_concernee, record_id, utilisateur_id, utilisateur_nom, details) VALUES (?, ?, ?, ?, ?, ?)',
      [
        'Modification',
        'fournisseurs',
        id,
        req.user.id,
        req.user.nom_complet,
        `Modification du fournisseur ${nom}`
      ]
    );

    res.json({
      success: true,
      message: 'Fournisseur mis à jour avec succès',
      data: updatedFournisseur[0]
    });
  } catch (error) {
    console.error('Error updating fournisseur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la mise à jour du fournisseur'
    });
  }
});

router.delete('/:id', requireRole(['Super Administrateur']), async (req, res) => {
  try {
    const { id } = req.params;

    const existingFournisseur = await query(
      'SELECT * FROM fournisseurs WHERE id = ?',
      [id]
    );

    if (existingFournisseur.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Fournisseur non trouvé'
      });
    }

    await query('DELETE FROM fournisseurs WHERE id = ?', [id]);

    await query(
      'INSERT INTO historique (action, table_concernee, record_id, utilisateur_id, utilisateur_nom, details) VALUES (?, ?, ?, ?, ?, ?)',
      [
        'Suppression',
        'fournisseurs',
        id,
        req.user.id,
        req.user.nom_complet,
        `Suppression du fournisseur ${existingFournisseur[0].nom}`
      ]
    );

    res.json({
      success: true,
      message: 'Fournisseur supprimé avec succès'
    });
  } catch (error) {
    console.error('Error deleting fournisseur:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la suppression du fournisseur'
    });
  }
});

export default router;
