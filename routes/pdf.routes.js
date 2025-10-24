import express from 'express';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const router = express.Router();

const EXPORTS_DIR = path.join(__dirname, '..', 'exports');

if (!fs.existsSync(EXPORTS_DIR)) {
  fs.mkdirSync(EXPORTS_DIR, { recursive: true });
}

router.post('/generate-rapport', async (req, res) => {
  try {
    const { type, data, filters } = req.body;

    const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
    const filename = `rapport-${type}-${timestamp}.html`;
    const filepath = path.join(EXPORTS_DIR, filename);

    const htmlContent = generateReportHTML(type, data, filters);

    fs.writeFileSync(filepath, htmlContent, 'utf8');

    res.json({
      success: true,
      message: 'Rapport généré avec succès',
      filename,
      downloadUrl: `/api/pdf/download/${filename}`
    });
  } catch (error) {
    console.error('Error generating report:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la génération du rapport',
      error: error.message
    });
  }
});

router.get('/download/:filename', (req, res) => {
  try {
    const { filename } = req.params;
    const filepath = path.join(EXPORTS_DIR, filename);

    if (!fs.existsSync(filepath)) {
      return res.status(404).json({
        success: false,
        message: 'Fichier non trouvé'
      });
    }

    res.download(filepath, filename, (err) => {
      if (err) {
        console.error('Error downloading file:', err);
        res.status(500).json({
          success: false,
          message: 'Erreur lors du téléchargement'
        });
      }
    });
  } catch (error) {
    console.error('Error downloading file:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors du téléchargement',
      error: error.message
    });
  }
});

router.get('/list', (req, res) => {
  try {
    const files = fs.readdirSync(EXPORTS_DIR);
    const fileDetails = files.map(filename => {
      const filepath = path.join(EXPORTS_DIR, filename);
      const stats = fs.statSync(filepath);
      return {
        filename,
        size: stats.size,
        createdAt: stats.birthtime,
        downloadUrl: `/api/pdf/download/${filename}`
      };
    });

    res.json({
      success: true,
      files: fileDetails
    });
  } catch (error) {
    console.error('Error listing files:', error);
    res.status(500).json({
      success: false,
      message: 'Erreur lors de la récupération des fichiers',
      error: error.message
    });
  }
});

function generateReportHTML(type, data, filters) {
  const now = new Date().toLocaleString('fr-FR');

  let content = '';
  let title = '';

  switch(type) {
    case 'stocks':
      title = 'Rapport des Stocks';
      content = generateStocksTable(data);
      break;
    case 'mouvements':
      title = 'Rapport des Mouvements';
      content = generateMouvementsTable(data);
      break;
    case 'commandes':
      title = 'Rapport des Commandes';
      content = generateCommandesTable(data);
      break;
    default:
      title = 'Rapport';
      content = '<p>Données non disponibles</p>';
  }

  const filterInfo = filters ? `
    <div style="background: #f3f4f6; padding: 15px; border-radius: 8px; margin: 20px 0;">
      <h3 style="margin: 0 0 10px 0; color: #374151; font-size: 14px;">Filtres appliqués:</h3>
      <div style="font-size: 12px; color: #6b7280;">
        ${Object.entries(filters).map(([key, value]) =>
          value ? `<span style="margin-right: 15px;"><strong>${key}:</strong> ${value}</span>` : ''
        ).join('')}
      </div>
    </div>
  ` : '';

  return `
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${title}</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      margin: 0;
      padding: 20px;
      background: #ffffff;
    }
    .header {
      text-align: center;
      margin-bottom: 30px;
      padding-bottom: 20px;
      border-bottom: 3px solid #0b3d0b;
    }
    .header h1 {
      margin: 0;
      color: #0b3d0b;
      font-size: 28px;
    }
    .header p {
      margin: 5px 0;
      color: #6b7280;
      font-size: 14px;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 20px;
      box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
    }
    th {
      background-color: #0b3d0b;
      color: white;
      padding: 12px;
      text-align: left;
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
    td {
      padding: 10px 12px;
      border-bottom: 1px solid #e5e7eb;
      font-size: 13px;
      color: #374151;
    }
    tr:nth-child(even) {
      background-color: #f9fafb;
    }
    tr:hover {
      background-color: #f3f4f6;
    }
    .footer {
      margin-top: 40px;
      padding-top: 20px;
      border-top: 1px solid #e5e7eb;
      text-align: center;
      color: #6b7280;
      font-size: 12px;
    }
    .badge {
      padding: 4px 8px;
      border-radius: 12px;
      font-size: 11px;
      font-weight: 600;
    }
    .badge-success { background: #d1fae5; color: #065f46; }
    .badge-warning { background: #fef3c7; color: #92400e; }
    .badge-danger { background: #fee2e2; color: #991b1b; }
    .badge-info { background: #dbeafe; color: #1e40af; }
    @media print {
      body { padding: 10px; }
      .no-print { display: none; }
    }
  </style>
</head>
<body>
  <div class="header">
    <h1>${title}</h1>
    <p>Système de Gestion des Stocks Militaires</p>
    <p>Généré le ${now}</p>
  </div>

  ${filterInfo}

  ${content}

  <div class="footer">
    <p>Document généré automatiquement par le Système de Gestion des Stocks</p>
    <p>&copy; ${new Date().getFullYear()} - Forces Armées Béninoises</p>
  </div>
</body>
</html>
  `;
}

function generateStocksTable(data) {
  if (!data || data.length === 0) {
    return '<p style="text-align: center; color: #6b7280;">Aucune donnée disponible</p>';
  }

  return `
    <table>
      <thead>
        <tr>
          <th>Article</th>
          <th>Catégorie</th>
          <th>Institution</th>
          <th>Quantité</th>
          <th>Emplacement</th>
          <th>Étagère</th>
          <th>Statut</th>
        </tr>
      </thead>
      <tbody>
        ${data.map(item => `
          <tr>
            <td><strong>${item.nom}</strong></td>
            <td>${item.categorie}</td>
            <td>${item.institution}</td>
            <td><strong>${item.quantite}</strong></td>
            <td>${item.emplacement}</td>
            <td>${item.etagere}</td>
            <td><span class="badge ${getStatusClass(item.statut)}">${item.statut}</span></td>
          </tr>
        `).join('')}
      </tbody>
    </table>
  `;
}

function generateMouvementsTable(data) {
  if (!data || data.length === 0) {
    return '<p style="text-align: center; color: #6b7280;">Aucune donnée disponible</p>';
  }

  return `
    <table>
      <thead>
        <tr>
          <th>Date</th>
          <th>Type</th>
          <th>Article</th>
          <th>Quantité</th>
          <th>Source/Destination</th>
          <th>Référence</th>
          <th>Utilisateur</th>
        </tr>
      </thead>
      <tbody>
        ${data.map(item => `
          <tr>
            <td>${new Date(item.date).toLocaleString('fr-FR')}</td>
            <td><span class="badge ${getMovementTypeClass(item.type)}">${item.type}</span></td>
            <td>${item.article_nom}</td>
            <td><strong>${item.quantite}</strong></td>
            <td>${item.source_destination}</td>
            <td>${item.reference}</td>
            <td>${item.utilisateur_nom}</td>
          </tr>
        `).join('')}
      </tbody>
    </table>
  `;
}

function generateCommandesTable(data) {
  if (!data || data.length === 0) {
    return '<p style="text-align: center; color: #6b7280;">Aucune donnée disponible</p>';
  }

  return `
    <table>
      <thead>
        <tr>
          <th>Numéro</th>
          <th>Institution</th>
          <th>Article</th>
          <th>Quantité</th>
          <th>Montant</th>
          <th>Statut</th>
          <th>Priorité</th>
          <th>Date Commande</th>
        </tr>
      </thead>
      <tbody>
        ${data.map(item => `
          <tr>
            <td><strong>${item.numero}</strong></td>
            <td>${item.institution}</td>
            <td>${item.article}</td>
            <td><strong>${item.quantite}</strong></td>
            <td>${formatCurrency(item.montant)}</td>
            <td><span class="badge ${getStatusClass(item.statut)}">${item.statut}</span></td>
            <td><span class="badge ${getPriorityClass(item.priorite)}">${item.priorite}</span></td>
            <td>${new Date(item.date_commande).toLocaleDateString('fr-FR')}</td>
          </tr>
        `).join('')}
      </tbody>
    </table>
  `;
}

function getStatusClass(statut) {
  const statusMap = {
    'Disponible': 'badge-success',
    'Stock faible': 'badge-warning',
    'Rupture': 'badge-danger',
    'En attente': 'badge-warning',
    'En production': 'badge-info',
    'Livrée': 'badge-success'
  };
  return statusMap[statut] || 'badge-info';
}

function getMovementTypeClass(type) {
  if (type && type.includes('Entrée')) return 'badge-success';
  return 'badge-danger';
}

function getPriorityClass(priorite) {
  const priorityMap = {
    'Haute': 'badge-danger',
    'Normale': 'badge-info',
    'Basse': 'badge-success'
  };
  return priorityMap[priorite] || 'badge-info';
}

function formatCurrency(amount) {
  return new Intl.NumberFormat('fr-FR', {
    style: 'currency',
    currency: 'XOF',
    minimumFractionDigits: 0
  }).format(amount);
}

export default router;
