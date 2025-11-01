# Projet universitaire — Base de données JO 2024

 🏆 **Note obtenue : 19,20/20 — 1er de la promotion**

Projet réalisé individuellement (normalement en binôme) dans le cadre du module **MS204**, visant à **concevoir et manipuler une base de données complète sur les Jeux Olympiques 2024**.  
Le travail était divisé en deux parties :  
- **Partie 1 :** modélisation (MCD) à partir d'un énoncé, génération du script SQL à partir du modèle PowerAMC, création des tables et génération d’un jeu de données à partir de fichiers Excel/CSV et d’instructions d’insertion.  
- **Partie 2 :** enrichissement de la base avec des insertions supplémentaires, ajouts de champs et contraintes (ON DELETE CASCADE, ON DELETE SET NULL), requêtes de visualisation (GROUP BY, HAVING, opérateurs, jointures), gestion des droits (GRANT), création de vues et réalisation d’une **interface Power BI** pour l’analyse.

---

## Contenu du projet

| Fichier | Description |
|----------|-------------|
| **`JO_MCD.mcd`** | Fichier **PowerAMC** contenant le **modèle conceptuel (MCD)** de la base des JO. |
| **`JO_MCD.pdf`** | Export PDF du **MCD**. |
| **`JO_Partie1_1.sql`** | Génération d'un jeu de données (fichier csv), requêtes **INSERT**, **UPDATE**, et premières **requêtes SELECT** de vérification. |
| **`JO_Partie1_2_3.sql`** | Script SQL généré depuis PowerAMC et modification du script (ajout de la table ATHLETE et PARTICIPATIONJO), création d'index sur clés étrangères |
| **`JO_Partie2.sql`** | Script principal de la **partie 2** : insertions dans les tables vides, ajouts de **contraintes** et de **vues**, requêtes avec **jointures, agrégations, opérateurs**, et gestion des droits **avec GRANT**. |
| **`JO_Partie2_Visualisation_PowerBI.pbix`** | Fichier Power BI contenant la visualisation finale des données des Jeux Olympiques 2024 (tableaux, cartes, graphiques et indicateurs). | 
| **`JO_Partie2_Visualisation_PowerBI.pdf`** | Export PDF du tableau de bord Power BI, présentant les mêmes visualisations et indicateurs clés sous format statique. |
| **`reponses_questions_POWERBI.txt`** | Réponses aux **questions de vérification Power BI**. |