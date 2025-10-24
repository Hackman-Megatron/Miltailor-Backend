import express from 'express';
import pool from '../config/database.js';
import { authenticateToken } from '../middleware/auth.js';
import PDFDocument from 'pdfkit';

const router = express.Router();

router.use(authenticateToken);

// Obtenir toutes les transactions avec filtres
router.get('/', async (req, res, next) => {
  try {
    const { startDate, endDate, categorie, type_activite } = req.query;
    let query = 'SELECT * FROM historique WHERE 1=1';
    const params = [];

    if (startDate) {
      query += ' AND date_action >= ?';
      params.push(startDate);
    }
    if (endDate) {
      query += ' AND date_action <= ?';
      params.push(endDate + ' 23:59:59');
    }
    if (categorie && categorie !== 'tous') {
      query += ' AND type_activite = ?';
      params.push(categorie);
    }
    if (type_activite) {
      query += ' AND type_activite = ?';
      params.push(type_activite);
    }

    query += ' ORDER BY date_action DESC';

    const [transactions] = await pool.query(query, params);
    res.json({ data: transactions });
  } catch (error) {
    next(error);
  }
});

// Obtenir le résumé des rapports avec cumul des commandes livrées
router.get('/resume', async (req, res, next) => {
  try {
    const { startDate, endDate, categorie } = req.query;
    let baseQuery = 'WHERE 1=1';
    const params = [];

    if (startDate) {
      baseQuery += ' AND date_action >= ?';
      params.push(startDate);
    }
    if (endDate) {
      baseQuery += ' AND date_action <= ? ';
      params.push(endDate + ' 23:59:59');
    }

    // Total des transactions
    const [totalResult] = await pool.query(
      `SELECT COUNT(*) as total FROM historique ${baseQuery}`,
      params
    );

    // Total par catégorie
    let categoryQuery = `SELECT type_activite, COUNT(*) as count FROM historique ${baseQuery}`;
    if (categorie && categorie !== 'tous') {
      categoryQuery += ' AND type_activite = ?';
      params.push(categorie);
    }
    categoryQuery += ' GROUP BY type_activite';

    const [parCategorie] = await pool.query(categoryQuery, params);

    // Total des commandes
    const [commandesResult] = await pool.query(
      `SELECT COUNT(*) as total FROM historique ${baseQuery} AND type_activite = 'commande'`,
      params.slice(0, params.length - (categorie && categorie !== 'tous' ? 1 : 0))
    );

    // Total des mouvements
    const [mouvementsResult] = await pool.query(
      `SELECT COUNT(*) as total FROM historique ${baseQuery} AND type_activite = 'mouvement'`,
      params.slice(0, params.length - (categorie && categorie !== 'tous' ? 1 : 0))
    );

    // Montant total de toutes les transactions dans l'historique
    const [montantHistoriqueResult] = await pool.query(
      `SELECT SUM(montant) as total FROM historique ${baseQuery}`,
      params.slice(0, params.length - (categorie && categorie !== 'tous' ? 1 : 0))
    );

    // Montant cumulé des commandes livrées
    let commandesLivreesQuery = `
      SELECT SUM(montant) as total 
      FROM commandes 
      WHERE statut = 'Livrée'
    `;
    const commandesParams = [];
    
    if (startDate) {
      commandesLivreesQuery += ' AND date_commande >= ?';
      commandesParams.push(startDate);
    }
    if (endDate) {
      commandesLivreesQuery += ' AND date_commande <= ?';
      commandesParams.push(endDate + ' 23:59:59');
    }

    const [commandesLivreesResult] = await pool.query(commandesLivreesQuery, commandesParams);

    // Nombre de commandes livrées
    let nbCommandesLivreesQuery = `
      SELECT COUNT(*) as total 
      FROM commandes 
      WHERE statut = 'Livrée'
    `;
    
    if (startDate) {
      nbCommandesLivreesQuery += ' AND date_commande >= ?';
    }
    if (endDate) {
      nbCommandesLivreesQuery += ' AND date_commande <= ?';
    }

    const [nbCommandesLivreesResult] = await pool.query(nbCommandesLivreesQuery, commandesParams);

    res.json({
      data: {
        total_transactions: totalResult[0].total,
        total_montant: montantHistoriqueResult[0].total || 0,
        total_montant_commandes_livrees: commandesLivreesResult[0].total || 0,
        nombre_commandes_livrees: nbCommandesLivreesResult[0].total || 0,
        commandes: commandesResult[0].total,
        mouvements: mouvementsResult[0].total,
        par_categorie: parCategorie,
      }
    });
  } catch (error) {
    next(error);
  }
});

// NOUVELLE ROUTE: Exporter le rapport en PDF
router.get('/export', async (req, res, next) => {
  try {
    const { startDate, endDate, categorie } = req.query;
    
    // Récupérer les données pour le rapport
    let query = 'SELECT * FROM historique WHERE 1=1';
    const params = [];

    if (startDate) {
      query += ' AND date_action >= ?';
      params.push(startDate);
    }
    if (endDate) {
      query += ' AND date_action <= ?';
      params.push(endDate + ' 23:59:59');
    }
    if (categorie && categorie !== 'tous') {
      query += ' AND type_activite = ?';
      params.push(categorie);
    }

    query += ' ORDER BY date_action DESC';

    const [transactions] = await pool.query(query, params);

    // Récupérer le résumé
    let baseQuery = 'WHERE 1=1';
    const resumeParams = [];

    if (startDate) {
      baseQuery += ' AND date_action >= ?';
      resumeParams.push(startDate);
    }
    if (endDate) {
      baseQuery += ' AND date_action <= ?';
      resumeParams.push(endDate + ' 23:59:59');
    }

    const [totalResult] = await pool.query(
      `SELECT COUNT(*) as total FROM historique ${baseQuery}`,
      resumeParams
    );

    const [commandesLivreesResult] = await pool.query(
      `SELECT SUM(montant) as total, COUNT(*) as count 
       FROM commandes 
       WHERE statut = 'Livrée'` +
      (startDate ? ' AND date_commande >= ?' : '') +
      (endDate ? ' AND date_commande <= ?' : ''),
      resumeParams
    );

    // Créer le PDF
    const doc = new PDFDocument({ margin: 50 });

    // Headers pour le téléchargement
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `attachment; filename=rapport-${startDate || 'debut'}-${endDate || 'fin'}.pdf`);

    // Pipe le PDF dans la réponse
    doc.pipe(res);

    // En-tête du rapport
    doc.fontSize(20).text('Rapport d\'Activités', { align: 'center' });
    doc.moveDown();
    
    doc.fontSize(12).text(`Période: ${startDate || 'Début'} au ${endDate || 'Fin'}`, { align: 'center' });
    if (categorie && categorie !== 'tous') {
      doc.text(`Catégorie: ${categorie}`, { align: 'center' });
    }
    doc.moveDown(2);

    // Résumé
    doc.fontSize(16).text('Résumé', { underline: true });
    doc.moveDown();
    
    doc.fontSize(12);
    doc.text(`Total des transactions: ${totalResult[0].total}`);
    doc.text(`Commandes livrées: ${commandesLivreesResult[0].count || 0}`);
    doc.text(`Montant cumulé des livraisons: ${formatCurrency(commandesLivreesResult[0].total || 0)}`);
    doc.moveDown(2);

    // Tableau des transactions
    doc.fontSize(16).text('Détail des Transactions', { underline: true });
    doc.moveDown();

    // En-têtes du tableau
    doc.fontSize(10);
    const tableTop = doc.y;
    const col1 = 50;
    const col2 = 150;
    const col3 = 250;
    const col4 = 350;
    const col5 = 480;

    doc.text('Date', col1, tableTop, { bold: true });
    doc.text('Type', col2, tableTop);
    doc.text('Action', col3, tableTop);
    doc.text('Utilisateur', col4, tableTop);
    doc.text('Montant', col5, tableTop);

    doc.moveDown();
    let y = doc.y;

    // Lignes du tableau
    transactions.slice(0, 50).forEach((transaction, index) => {
      if (y > 700) {
        doc.addPage();
        y = 50;
      }

      const date = new Date(transaction.date_action).toLocaleDateString('fr-FR');
      doc.fontSize(9);
      doc.text(date, col1, y, { width: 90 });
      doc.text(transaction.type_activite || '-', col2, y, { width: 90 });
      doc.text(transaction.action || '-', col3, y, { width: 90 });
      doc.text(transaction.utilisateur_nom || 'Système', col4, y, { width: 120 });
      doc.text(transaction.montant ? formatCurrency(transaction.montant) : '-', col5, y, { width: 80 });

      y += 20;
    });

    if (transactions.length > 50) {
      doc.moveDown(2);
      doc.fontSize(10).text(`... et ${transactions.length - 50} autres transactions`, { align: 'center', italics: true });
    }

    // Pied de page
    doc.fontSize(8).text(
      `Généré le ${new Date().toLocaleDateString('fr-FR')} à ${new Date().toLocaleTimeString('fr-FR')}`,
      50,
      doc.page.height - 50,
      { align: 'center' }
    );

    // Finaliser le PDF
    doc.end();

  } catch (error) {
    console.error('Error generating PDF:', error);
    next(error);
  }
});

// Fonction helper pour formater les montants
function formatCurrency(amount) {
  return new Intl.NumberFormat('fr-FR', {
    style: 'currency',
    currency: 'XAF',
    minimumFractionDigits: 0,
    maximumFractionDigits: 0,
  }).format(amount || 0);
}

// Obtenir les rapports par catégorie
router.get('/categorie/:type', async (req, res, next) => {
  try {
    const { type } = req.params;
    const { startDate, endDate } = req.query;
    
    let query = 'SELECT * FROM historique WHERE type_activite = ?';
    const params = [type];

    if (startDate) {
      query += ' AND date_action >= ?';
      params.push(startDate);
    }
    if (endDate) {
      query += ' AND date_action <= ?';
      params.push(endDate + ' 23:59:59');
    }

    query += ' ORDER BY date_action DESC';

    const [data] = await pool.query(query, params);
    res.json({ data });
  } catch (error) {
    next(error);
  }
});

// Obtenir les rapports de production
router.get('/productions', async (req, res, next) => {
  try {
    const { startDate, endDate } = req.query;
    let query = `
      SELECT 
        m.*,
        a.nom as article_nom,
        a.categorie
      FROM mouvements m
      LEFT JOIN articles a ON m.article_id = a.id
      WHERE m.type = 'Production'
    `;
    const params = [];

    if (startDate) {
      query += ' AND m.date_mouvement >= ?';
      params.push(startDate);
    }
    if (endDate) {
      query += ' AND m.date_mouvement <= ?';
      params.push(endDate + ' 23:59:59');
    }

    query += ' ORDER BY m.date_mouvement DESC';

    const [data] = await pool.query(query, params);
    res.json({ data });
  } catch (error) {
    next(error);
  }
});

// Obtenir les rapports de livraison
router.get('/livraisons', async (req, res, next) => {
  try {
    const { startDate, endDate } = req.query;
    let query = `
      SELECT * FROM commandes 
      WHERE statut = 'Livrée'
    `;
    const params = [];

    if (startDate) {
      query += ' AND date_commande >= ?';
      params.push(startDate);
    }
    if (endDate) {
      query += ' AND date_commande <= ?';
      params.push(endDate + ' 23:59:59');
    }

    query += ' ORDER BY date_commande DESC';

    const [data] = await pool.query(query, params);
    
    // Calculer le total
    const [totalResult] = await pool.query(
      `SELECT SUM(montant) as total FROM commandes WHERE statut = 'Livrée'` +
      (startDate ? ' AND date_commande >= ?' : '') +
      (endDate ? ' AND date_commande <= ?' : ''),
      params
    );

    res.json({ 
      data,
      total_montant: totalResult[0].total || 0
    });
  } catch (error) {
    next(error);
  }
});

export default router;