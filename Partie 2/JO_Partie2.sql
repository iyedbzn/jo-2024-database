--  nom du schéma oracle : bouz0078

-- 1. Chargement de la base JO_2024
-- a) Tables TYPESITE, PANIER et DEPARTEMENT

-- TYPESITE
INSERT INTO TYPESITE 
    VALUES (1, 'Centre aquatique');
    
INSERT INTO TYPESITE 
    VALUES (2, 'Espace urbain emblématique');
    
INSERT INTO TYPESITE 
    VALUES (3, 'Salle intérieure');
    
INSERT INTO TYPESITE 
    VALUES (4, 'Site naturel/plein air');
    
INSERT INTO TYPESITE 
    VALUES (5, 'Stade');
    
INSERT INTO TYPESITE 
    VALUES (6, 'Vélodrome');
    

-- PANIER
INSERT INTO PANIER 
    VALUES (1, 'Préliminaires/Séries');
    
INSERT INTO PANIER 
    VALUES (2, 'Qualifications');
    
INSERT INTO PANIER 
    VALUES (3, 'Demi-finales');
    
INSERT INTO PANIER 
    VALUES (4, 'Finales');
    
INSERT INTO PANIER 
    VALUES (5, 'Eliminatoires');
    
INSERT INTO PANIER 
    VALUES (6, 'Repêchage');
    
INSERT INTO PANIER 
    VALUES (7, 'Match pour le bronze');
    
INSERT INTO PANIER 
    VALUES (8, 'Entraînements');
    
INSERT INTO PANIER 
    VALUES (9, 'Match de classement');
    
INSERT INTO PANIER 
    VALUES (10, 'Inclassables');
    
-- DEPARTEMENT 
INSERT INTO DEPARTEMENT 
    VALUES ('06', 'Alpes-Maritimes');
    
INSERT INTO DEPARTEMENT 
    VALUES ('13', 'Bouches-du-Rhône');
    
INSERT INTO DEPARTEMENT 
    VALUES ('33', 'Gironde');
    
INSERT INTO DEPARTEMENT
    VALUES ('36', 'Indre');
    
INSERT INTO DEPARTEMENT 
    VALUES ('42', 'Loire');
    
INSERT INTO DEPARTEMENT
    VALUES ('44', 'Loire-Atlantique');
    
INSERT INTO DEPARTEMENT
    VALUES ('59', 'Nord');
    
INSERT INTO DEPARTEMENT
    VALUES ('69', 'Rhône');
    
INSERT INTO DEPARTEMENT
    VALUES ('75', 'Paris');
    
INSERT INTO DEPARTEMENT
    VALUES ('77', 'Seine-et-Marne');
    
INSERT INTO DEPARTEMENT
    VALUES ('78', 'Yvelines');
    
INSERT INTO DEPARTEMENT
    VALUES ('92', 'Hauts-de-Seine');
    
INSERT INTO DEPARTEMENT
    VALUES ('93', 'Seine-Saint-Denis');
    
INSERT INTO DEPARTEMENT
    VALUES ('987', 'Nouvelle-Calédonie');
    


-- c) Tables DISCIPLINE et ATHLETE
-- DISCIPLINE

-- correction d'une petite erreur dans la partie 1 de la saé

ALTER TABLE DISCIPLINE
MODIFY libDiscipAn VARCHAR2(60) null;

-- récupérer les données de la table JO2024.DISCIPLINE_IMPORT
INSERT INTO DISCIPLINE
SELECT cdDiscip, libDiscipFr, libDiscipAn
FROM JO2024.DISCIPLINE_IMPORT;


-- ATHLETE
-- Ajouter un champ cdDiscip à la table (avec contrainte de clé étrangère)
ALTER TABLE ATHLETE
    ADD cdDiscip CHAR(4) not null
    ADD CONSTRAINT fk_cdDiscip FOREIGN KEY (cdDiscip)
        REFERENCES DISCIPLINE (cdDiscip) ;
        
-- Récupérer la discipline correspondante de chaque athlète dans la table
-- JO2024.ATHLETE_IMPORT pour mettre à jour le champ cdDiscip de la table ATHLETE

UPDATE ATHLETE
SET cdDiscip = (SELECT discipline
                FROM JO2024.ATHLETE_IMPORT
                WHERE numero = numAth);
                
-- d) Tables PARTICIPATIONJO et EPREUVE
-- EPREUVE
INSERT INTO EPREUVE (cdSite, numEpr, cdPanier, cdDiscip, nomEpr, phase, genreEpr, typeEpr,
    dateDeb, dateFin, tarif, tarifR)
SELECT cdSite, numEpr, cdPanier, cdDiscip, nomEpr, phase, genreEpr, typeEpr, 
    dateDeb, dateFin, tarif, tarifR
FROM JO2024.EPREUVE_IMPORT;

-- PARTICIPATIONJO
INSERT INTO PARTICIPATIONJO
SELECT DISTINCT numAth, cdSite, numEpr
FROM JO2024.PARTICIPATION_IMPORT p
WHERE EXISTS (SELECT NULL
              FROM ATHLETE a
              WHERE a.numAth = p.numAth)
              
    and EXISTS (SELECT NULL
                FROM EPREUVE e
                WHERE e.cdSite = p.cdSite and e.numEpr = p.numEpr) ;

-- e) Table ACCUEIL

DELETE FROM ACCUEIL
WHERE cdDiscip not in (SELECT cdDiscip FROM DISCIPLINE)
    or cdSite not in (SELECT cdSite FROM SITE);


ALTER TABLE ACCUEIL ADD (
    CONSTRAINT pk_accueil PRIMARY KEY (cdDiscip, cdSite),
    
    CONSTRAINT fk_cdDiscip_accueil FOREIGN KEY (cdDiscip)
        REFERENCES DISCIPLINE (cdDiscip),
        
    CONSTRAINT fk_cdSite_accueil FOREIGN KEY (cdSite)
        REFERENCES SITE (cdSite) 
);

-- f) Table ACHAT
--> Méthode utilisée : insertion manuelle avec des valeurs précises

/* Insérer des achats pour une seule et même personne à toutes les épreuves prévues
au Trocadéro et au moins pour une autre épreuve hors de Paris. */

-- Epreuves au Trocadéro
SELECT s.cdSite, numEpr
FROM EPREUVE e
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE lower(nomSite) = 'trocadéro';
--> numEpr de 1 à 5

-- Epreuves hors de Paris
SELECT DISTINCT numEpr
FROM EPREUVE e
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE s.cdDpt <> '75'
ORDER BY 1;

SELECT DISTINCT s.cdSite
FROM EPREUVE e
    JOIN SITE s ON (e.cdSite = s.cdSite)
WHERE s.cdDpt <> '75';

--> numEpr de 1 à 210  et (au hasard) AQC comme cdSite 


-- choisir une personne (au hasard : française)
SELECT * 
FROM PERSONNE
WHERE cdPays = 'FRA';
--> je choisis Cruz Whitney avec numPers = 56

--INSERTIONS
-- trocadero
INSERT INTO ACHAT
    VALUES (56, 'TRO', 1,SYSDATE, 2, 1, 'CB');

INSERT INTO ACHAT
    VALUES (56, 'TRO', 2, SYSDATE - 500, 2, 1, 'CB');

INSERT INTO ACHAT
    VALUES (56, 'TRO', 3, SYSDATE - 30, 3, 2, 'CB');

INSERT INTO ACHAT
    VALUES (56, 'TRO', 4, SYSDATE - 7, 1, 0, 'CB');

INSERT INTO ACHAT
    VALUES (56, 'TRO', 5, SYSDATE - 1, 4, 3, 'CB');

-- hors de Paris
INSERT INTO ACHAT
    VALUES (56, 'AQC', 8, SYSDATE - 365, 2, 1, 'CB');



/* Insérer des achats pour au moins 5 personnes différentes à des épreuves ayant lieu
dans une Aréna et faire en sorte qu’il y ait des épreuves du panier « Finales » (mais
pas que) */

-- cdSite dont le nom contient "Aréna"
SELECT cdSite, nomSite
FROM SITE
WHERE UPPER(nomSite) like '%ARENA%';
--> BCY, CDM, CPL, DEF, NPA, SP1, SP4, SP6

-- numEpr qui ont lieu dans ces sites
SELECT DISTINCT numEpr
FROM EPREUVE 
WHERE cdSite in (SELECT cdSite
                 FROM SITE
                 WHERE UPPER(nomSite) like '%ARENA%')
ORDER BY numEpr;
--> numEpr 1 à 1590 

-- voir quel cdPanier correspond à "Finales"
SELECT * FROM PANIER;
--> cdPanier = 4

-- Epreuves dans une Aréna et sont des finales
SELECT cdSite, numEpr
FROM EPREUVE
WHERE cdPanier = 4
    and cdSite in (SELECT cdSite
                   FROM SITE
                   WHERE UPPER(nomSite) like '%ARENA%');
                   
-- Epreuves dans une Arena mais ne sont pas des finales 
SELECT cdSite, numEpr
FROM EPREUVE
WHERE cdPanier <> 4
    and cdSite in (SELECT cdSite
                   FROM SITE
                   WHERE UPPER(nomSite) like '%ARENA%');      
                   
-- INSERTIONS

    -- finales
INSERT INTO ACHAT
    VALUES (57, 'CDM', 1285, SYSDATE, 3, 1, 'CB');

INSERT INTO ACHAT
    VALUES (58, 'CPL', 561, SYSDATE - 10, 2, 1, 'CB');

-- pas finales
INSERT INTO ACHAT
    VALUES (59, 'CPL', 103, SYSDATE - 20, 1, 0, 'CB');

INSERT INTO ACHAT
    VALUES (60, 'NPA', 121, SYSDATE - 90, 2, 1, 'CB');

INSERT INTO ACHAT
    VALUES (61, 'SP4', 520, SYSDATE - 120, 3, 3, 'CB');


/*
Insérer des achats ayant lieu sur d’autres sites de votre choix (à Paris et hors de
Paris).
*/
    
INSERT INTO ACHAT 
    VALUES (62, 'RGA', 900, SYSDATE - 700, 2, 2, 'CB');
    
INSERT INTO ACHAT 
    VALUES (63, 'VE1', 2, SYSDATE - 300, 3, 1, 'CB');
    
INSERT INTO ACHAT 
    VALUES (64, 'AQC', 3, SYSDATE - 120, 5, 4, 'CB');

INSERT INTO ACHAT 
    VALUES (65, 'VN1', 6, SYSDATE - 250, 2, 1, 'CB');

INSERT INTO ACHAT 
    VALUES (66, 'BCY', 22, SYSDATE - 90, 2, 1, 'CB');

INSERT INTO ACHAT 
    VALUES (67, 'ALX', 7, SYSDATE - 200, 3, 2, 'CB');
    
INSERT INTO ACHAT 
    VALUES (68, 'DEF', 110, SYSDATE - 100, 1, 1, 'CB');
    
INSERT INTO ACHAT 
    VALUES (69, 'GRP', 553, SYSDATE - 2, 3, 1, 'CB');

INSERT INTO ACHAT 
    VALUES (70, 'LBO', 18, SYSDATE - 14, 4, 2, 'CB');

INSERT INTO ACHAT 
    VALUES (71, 'TAH', 28, SYSDATE - 21, 2, 2, 'CB');



-- 2. Extractions de la base
    -- a) Figures imposées

/* 1. Liste des personnes ayant déjà acheté au moins une fois des billets pour une épreuve 
ayant lieu sur un site situéhors de Paris. */

--> 8 lignes obtenues

-- jointures
SELECT pnomPers || '-' || nomPers as "Personne",
    UPPER(nomFr) as "Pays"
FROM PERSONNE pe
    JOIN PAYS pa ON (pe.cdPays = pa.cdPays)
    JOIN ACHAT a ON (pe.numPers = a.numPers)
    JOIN SITE s ON (a.cdSite = s.cdSite)
WHERE cdDpt <> '75' ;

-- sous requêtes
SELECT pnomPers || '-' || nomPers as "Personne",
    UPPER(nomFr) as "Pays"
FROM PERSONNE pe
    JOIN PAYS pa ON (pe.cdPays = pa.cdPays)
WHERE numPers IN (SELECT numPers
                  FROM ACHAT
                  WHERE cdSite IN (SELECT cdSite 
                                   FROM SITE
                                   WHERE cdDpt <> '75')
                    );
                    
                                            
/* 2. Liste des épreuves des paniers dont le libéllé contient le mot « final » de type individuel 
se déroulant dans une ARENA. Afficher également le montant de la recette. Tri par panier. */

--> 3 lignes obtenues

SELECT nomEpr as "Epreuve",
    libPanier as "Panier",
    nomSite as "Site",
    nbBil as "Nb. Billets",
    nbBilTR as "Nb. Billets tarif réduit",
    tarif as "Tarif",
    tarifR as "Tarif Réduit",
    ((tarif * nbBil - tarif * nbBilTR) + tarifR * nbBilTR) as "Recette"
FROM PANIER p 
    JOIN EPREUVE e ON (p.cdPanier = e.cdPanier)
    JOIN SITE s ON (e.cdSite = s.cdSite)
    JOIN ACHAT a ON (e.cdSite = a.cdSite and e.numEpr = a.numEpr) 
WHERE UPPER(typeEpr) in ('ATH', 'HATH')
    and UPPER(nomSite) like '%ARENA%'
    and UPPER(libPanier) like '%FINAL%'
ORDER BY 2;


/* 3. Liste des sites (nomSite) dont le type commence par les mots « espace urbain » avec les
disciplines qu’il peut accueillir (afficher le libellé de la discipline).
Afficher aussi les sites pour lesquels on n’a enregistré aucune discipline.
Tri par site puis par discipline. */

--> 26 lignes obtenues

SELECT nomSite as "Site",
    libDiscipFr as "Discipline"
FROM SITE s
    JOIN TYPESITE t ON (s.numTpSite = t.numTpSite)
    LEFT JOIN ACCUEIL a ON (s.cdSite = a.cdSite)
    LEFT JOIN DISCIPLINE d ON (a.cdDiscip = d.cdDiscip)
WHERE lower(libTpSite) like 'espace urbain%'
ORDER BY 1, 2;


/* 4. Donner la liste des athlètes (nom, prenom, discipline) qui représente un autre pays que
celui correspondant à leur nationalité et qui ne participent à aucune épreuve.
Donner au moins 3 versions possibles donnant ce résultat.

AVEC Bonus : Afficher pour chaque athlète le nom pays qu’il représente et celui de sa nationalité. */

--> 8 lignes obtenues

-- avec (NOT) EXISTS
SELECT nomAth as "Nom Athlète",
    pnomAth as "Prénom Athlète",
    libDiscipFr as "Discipline",
    p1.nomFr as "Pays représenté",
    p2.nomFr as "Nationalité"
FROM ATHLETE a
    JOIN DISCIPLINE d ON (a.cdDiscip = d.cdDiscip)
    JOIN PAYS p1 ON (a.cdPays = p1.cdPays)
    JOIN PAYS p2 ON (a.cdNation = p2.cdPays)
WHERE a.cdPays <> a.cdNation
    and NOT EXISTS (SELECT NULL
                    FROM PARTICIPATIONJO p
                    WHERE p.numAth = a.numAth ) ;
    
-- avec jointure externe + is null    
SELECT nomAth as "Nom Athlète",
    pnomAth as "Prénom Athlète",
    libDiscipFr as "Discipline",
    p1.nomFr as "Pays représenté",
    p2.nomFr as "Nationalité"
FROM ATHLETE a
    JOIN DISCIPLINE d ON (a.cdDiscip = d.cdDiscip)
    JOIN PAYS p1 ON (a.cdPays = p1.cdPays)
    JOIN PAYS p2 ON (a.cdNation = p2.cdPays)
    LEFT JOIN PARTICIPATIONJO p ON (a.numAth = p.numAth)
WHERE a.cdPays <> a.cdNation
    and p.numAth is null;

-- avec MINUS 
SELECT nomAth as "Nom Athlète",
    pnomAth as "Prénom Athlète",
    libDiscipFr as "Discipline",
    p1.nomFr as "Pays représenté",
    p2.nomFr as "Nationalité"
FROM ATHLETE a
    JOIN DISCIPLINE d ON (a.cdDiscip = d.cdDiscip)
    JOIN PAYS p1 ON (a.cdPays = p1.cdPays)
    JOIN PAYS p2 ON (a.cdNation = p2.cdPays)
WHERE a.cdPays <> a.cdNation

MINUS

SELECT nomAth,
    pnomAth,
    libDiscipFr,
    p1.nomFr,
    p2.nomFr
FROM ATHLETE a
    JOIN DISCIPLINE d ON (a.cdDiscip = d.cdDiscip)
    JOIN PAYS p1 ON (a.cdPays = p1.cdPays)
    JOIN PAYS p2 ON (a.cdNation = p2.cdPays)
    JOIN PARTICIPATIONJO p ON (a.numAth = p.numAth) ;
    
    
/* 5. Listes de toutes les personnes (spectateur ou athlète) français nés avant le 05 octobre 1985.
Afficher le NOM-Prénom (en respectant cette casse : KARABATIC Nikola), l’année de naissance
et le type (« SPECTATEUR » ou « ATHLETE ») des personnes. Tri par ordre alphabétique. */

--> 19 lignes obtenues

SELECT UPPER(nomAth) || ' ' || INITCAP(pnomAth) as "Personne",
    EXTRACT(YEAR FROM a.dateNais) as "Année de naissance",
    'ATHLETE' as "Type"
FROM ATHLETE a 
    JOIN PAYS pa ON (a.cdPays = pa.cdPays)
WHERE UPPER(nomFr) = 'FRANCE'
    and a.dateNais < TO_DATE('05/10/1985', 'DD/MM/YYYY') 
    
UNION

SELECT UPPER(nomPers) || ' ' || pnomPers ,
    EXTRACT(YEAR FROM p.dateNais),
    'SPECTATEUR'
FROM PERSONNE p
    JOIN PAYS pa ON (p.cdPays = pa.cdPays)
WHERE UPPER(nomFr) = 'FRANCE'
    and p.dateNais < TO_DATE('05/10/1985', 'DD/MM/YYYY')

ORDER BY 1;


    -- b) Figures libres
    
/* 6. Ecrire une requête utilisant une fonction d’agrégat au choix (un seul groupe) et une sous requête. */

--> Afficher le nombre de sites dont le type est le plus représenté.

--> Stade : 15 sites  (1 ligne obtenue)
SELECT libTpSite as "Type de site le plus représenté",
    COUNT(cdSite) as "Nb. Sites"
FROM SITE s
    JOIN TYPESITE ts ON (s.numTpSite = ts.numTpSite)
GROUP BY libTpSite
HAVING COUNT(cdSite) = (SELECT MAX(COUNT(cdSite))
                        FROM SITE
                        GROUP BY numTpSite) ;

/* 7. Ecrire une requête utilisant une fonction d’agrégat au choix (plusieurs groupes), l’opérateur
BETWEEN et une jointure externe. */

--> Nombre moyen de billets vendus par site, pour les épreuves débutant entre le 1er et le 7 Août 2024,
--  même si aucun achat n'a été fait

--> 35 lignes obtenues
SELECT nomSite as "Site", 
    COUNT(a.numEpr) as "Nb. d'achats",
    NVL(AVG(nbBil), 0) as "Billets moyens"
FROM SITE s 
    JOIN EPREUVE e ON (s.cdSite = e.cdSite)
    LEFT JOIN ACHAT a ON (e.cdSite = a.cdSite and e.numEpr = a.numEpr)
WHERE dateDeb BETWEEN TO_DATE('01/08/2024', 'DD/MM/YYYY') and TO_DATE('07/08/2024', 'DD/MM/YYYY')
GROUP BY nomSite
ORDER BY 3 DESC, 1;

/* 8. Ecrire une requête utilisant, au moins 3 tables, une fonction d’agrégat au choix
(plusieurs groupes) et une sélection sur les groupes. */

--> Moyenne des billets achetés par discipline et par site pour les groupes où la moyenne est au moins de 2 billets.

--> 14 lignes obtenues
SELECT libDiscipFr as "Discipline",
    nomSite as "Site",
    ROUND(AVG(nbBil),2) as "Moyenne billets"
FROM SITE s 
    JOIN ACHAT a ON (s.cdSite = a.cdSite)
    JOIN EPREUVE e ON (a.cdSite = e.cdSite and a.numEpr = e.numEpr)
    JOIN DISCIPLINE d ON (e.cdDiscip = d.cdDiscip)
GROUP BY libDiscipFr, nomSite
HAVING AVG(nbBil) >= 2
ORDER BY 3 DESC;
   
   
/* 9. Ecrire une requête utilisant une condition utilisant NULL/NOT NULL ainsi qu’une fonction
d’agrégat sur deux niveaux dans une sous-requête. */ 

--> Disciplines ayant eu des participations dans des sites parisiens, 
--  dont le nombre dépasse le total des participations enregistrées dans les Bouches-du-Rhône

--> 6 lignes
SELECT libDiscipFr as "Discipline",
    COUNT(p.numAth) as "Nb. Participations Paris"
FROM PARTICIPATIONJO p
    JOIN EPREUVE e ON (p.numEpr = e.numEpr)
    JOIN DISCIPLINE d ON (e.cdDiscip = d.cdDiscip)
    JOIN SITE s ON (p.cdSite = s.cdSite)
WHERE arrond is not null
GROUP BY libDiscipFr
HAVING COUNT(p.numAth) > (SELECT COUNT(pp.numAth)
                          FROM PARTICIPATIONJO pp
                              JOIN SITE ss ON (pp.cdSite = ss.cdSite)
                          WHERE cdDpt = '13') ;


/* 10.Ecrire une requête correspondant à une division. */

--> Liste des personnes qui ont acheté des billets pour toutes les épreuves ayant lieu au Trocadéro
--> explication : il ne doit exiter aucune épreuve du Trocadéro que la personne n'ait pas achetée.

--> 1 ligne : CRUZ Whitney (logiquement par rapport à l'exercice f )
SELECT UPPER(nomPers) || ' ' || pnomPers as "Personne",
    numPers
FROM PERSONNE p
WHERE NOT EXISTS (SELECT numEpr                  -- liste de toutes les épreuves du trocadéro
                  FROM EPREUVE  
                  WHERE cdSite = 'TRO'
                  
                  MINUS                          -- dont on retire
                  
                  SELECT numEpr                  -- les épreuves achetées par la personne
                  FROM ACHAT a
                  WHERE a.numPers = p.numPers);
                  


    -- c) Droits et privilèges 

-- • L’accès en écriture, modification et suppression de la table SITE
GRANT SELECT, UPDATE, DELETE ON SITE TO AIT0131;

/* L’accès en modification (uniquement pour les colonnes nbBil, nbBilTR,
dateAchat et modeReglt)et en suppression sur la table ACHAT. */
GRANT SELECT, UPDATE(nbBil, nbBilTR, dateAchat, modeReglt) ON ACHAT TO AIT0131;
    
GRANT SELECT, DELETE ON ACHAT TO AIT0131;

/* L’accès en insertion et modification de la table EPREUVE mais uniquement pour le
numSite, le numEpr, le nomEpr et les dateDeb et dateFin des Epreuves ayant
lieu en Aout 2024 dans ce département 36. */
CREATE OR REPLACE VIEW EPREUVEBIS as 
    SELECT e.cdSite, numEpr, nomEpr, dateDeb, dateFin, phase
    FROM EPREUVE e
        JOIN SITE s ON (e.cdSite = s.cdSite)
    WHERE TO_CHAR(dateDeb, 'MM/YYYY') = '08/2024'
        and TO_CHAR(dateFin, 'MM/YYYY') = '08/2024'
        and cdDpt = '36' ;
        
GRANT SELECT, INSERT, UPDATE ON EPREUVEBIS TO AIT0131;

-- Grâce à la connexion sur le compte ORACLE du second membre de votre binôme : AIT0131

/* (connexion : AIT0131) Modifier la date de début de l’épreuve dont le nom est « SKEET MEN » et dont la phase
contient le mot « FINAL » qui a lieu en Indre (36) en Aout 2024 : elle est décalée de 30
jours (dateDeb et dateFin). */

UPDATE BOUZ0078.EPREUVEBIS 
SET dateDeb = dateDeb + 30,
    dateFin = dateFin + 30
WHERE UPPER(nomEpr) = 'SKEET MEN'
    and UPPER(phase) like '%FINAL%'
    and cdSite = (SELECT cdSite
                  FROM BOUZ0078.SITE
                  WHERE cdDpt = '36')
    and TO_CHAR(dateDeb, 'MM/YYYY') = '08/2024'
    and TO_CHAR(dateFin, 'MM/YYYY') = '08/2024' ;


/* (connexion : AIT0131) Supprimer les achats dont la date est postérieure 
à la date de fin de l’épreuve concernée. */

DELETE FROM BOUZ0078.ACHAT a
WHERE dateAchat > (SELECT dateFin
                   FROM BOUZ0078.EPREUVEBIS e
                   WHERE (e.cdSite = a.cdSite) and (e.numEpr = a.numEpr));


-- 3. Visualisation des données (power BI)
    -- a) Préparation et Transformation des données

-- Donner le nombre de lignes de table ATHLETE et EPREUVE.
--> ATHLETE : 8686
--> EPREUVE : 12543







