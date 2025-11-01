--  nom du schéma oracle : bouz0078

-- 1. Génération d’un jeu de données

-- b) Création de la table PERSONNE. 

ALTER TABLE PERSONNE ADD (
    CONSTRAINT pk_personne PRIMARY KEY (numPers)
);


-- c) Table des pays

ALTER TABLE PAYS ADD (
    CONSTRAINT pk_pays PRIMARY KEY (cdPays)
);


-- d) Relier les deux tables

/* 
Ecrire une requête qui donne la liste des pays, dans l’ordre alphabétique, de la table PERSONNE
qui ne figurent pas parmi la liste des noms (en anglais) de la table PAYS. 
*/

SELECT DISTINCT pays as "Pays"
FROM PERSONNE
WHERE pays NOT IN (SELECT nomAng
                   FROM PAYS)
ORDER BY pays;

/* 
Ecrire les requêtes UPDATE permettant de remplacer les valeurs incorrectes : 

table PAYS : 
*/

UPDATE PAYS
SET nomFr = SUBSTR(nomFr, 1, LENGTH(nomFr) - 1)
WHERE SUBSTR(nomFr, -1, 1) = ' ' ;

UPDATE PAYS
SET nomAng = SUBSTR(nomAng, 1, LENGTH(nomAng) - 1)
WHERE SUBSTR(nomAng, -1, 1) = ' ' ;


-- table PERSONNE : 

UPDATE PERSONNE
SET pays = 'Viet Nam'
WHERE UPPER(pays) = 'VIETNAM';

UPDATE PERSONNE
SET pays = 'United Kingdom of Great Britain and Northern Ireland'
WHERE UPPER(pays) = 'UNITED KINGDOM';

UPDATE PERSONNE
SET pays = 'Korea (the Republic of)'
WHERE UPPER(pays) = 'SOUTH KOREA';

UPDATE PERSONNE
SET pays = 'United States of America'
WHERE UPPER(pays) = 'UNITED STATES';

/*
Ajouter une colonne cdPays CHAR(3) à la table PERSONNE et la remplir (UPDATE) avec le
code du pays correspondant au nom anglais du pays contenu dans la colonne PAYS
*/

ALTER TABLE PERSONNE ADD (
    cdPays CHAR(3)
);

UPDATE PERSONNE p
SET cdPays = (SELECT pa.cdPays
              FROM PAYS pa
              WHERE nomAng = p.pays);
              
-- Supprimer la colonne PAYS de la table PERSONNE (devenue inutile).

ALTER TABLE PERSONNE 
DROP COLUMN pays ;

/*
Ajouter la contrainte de clé étrangère sur la table PERSONNE pour mettre en place l’intégrité
référentielle entre les tables PERSONNE et PAYS.
*/

ALTER TABLE PERSONNE ADD (
    CONSTRAINT fk_prsn_pays FOREIGN KEY (cdPays)
                            REFERENCES PAYS(cdPays) ) ;


-- Ecrire la requête de suppression du pays « France » de la table PAYS puis exécuter la requête.

DELETE FROM PAYS
WHERE UPPER(nomFr) = 'FRANCE';

/* Que se passe-t-il ? Justifier.

-> Nous obtenons une erreur de violation de contrainte lié a la clé étrangère cdPays de la table PERSONNE
car tant qu'une personne a pour pays 'FRANCE', il est interdit de supprimer le pays dans la table PAYS.
*/


-- e) Requêtes sur les tables PERSONNE et PAYS

-- R1 : Nombre de pays différents représentés dans la table PERSONNE

SELECT COUNT(DISTINCT cdPays) as "Nb. Pays"
FROM PERSONNE ;

-- R2 : Nombre de personnes par région de France ou de Belgique. Tri par pays, puis par région.

SELECT nomFr as "Pays",
    region as "Région",
    COUNT(numPers) as "Nb. Personnes"
FROM PAYS pa
    JOIN PERSONNE p ON (pa.cdPays = p.cdPays)
WHERE UPPER(nomFr) IN ('FRANCE', 'BELGIQUE')
GROUP BY nomFr, region
ORDER BY 1, 2;

-- R3 : Nombre de personnes par pays, uniquement pour les pays recensant plus 8 personnes.

SELECT nomFr as "Pays",
    COUNT(numPers) as "Nb. Personnes"
FROM PAYS pa
    JOIN PERSONNE p ON (pa.cdPays = p.cdPays)
GROUP BY nomFr
HAVING COUNT(numPers) > 8 ;

-- R4 : Nom et prénom de la personne la plus âgée, tous pays confondus.

SELECT nomPers || ' ' || pnomPers  as "Personne la plus âgée"
FROM PERSONNE
WHERE dateNais = (SELECT MIN(dateNais)
                  FROM PERSONNE) ;


-- R5 : Pays avec le plus grand nombre de personnes. 

SELECT nomFr as "Pays",
    COUNT(numPers) as "Nb. Personnes"
FROM PAYS pa
    JOIN PERSONNE p ON (pa.cdPays = p.cdPays)
GROUP BY nomFr
HAVING COUNT(numPers) = (SELECT MAX(COUNT(numPers))
                         FROM PERSONNE p2
                            JOIN PAYS pa2 ON (p2.cdPays = pa2.cdPays)
                         GROUP BY pa2.nomFr);


-- R6 : Pour chaque pays présent dans la table PERSONNE, nom, prénom et âge du doyen du pays. 
-- Tri par âge décroissant.


SELECT nomFr as "Pays",
    nomPers || ' ' || pnomPers as "Doyen",
    TRUNC(MONTHS_BETWEEN(SYSDATE, dateNais)/12) as "Âge"
FROM PAYS pa
    JOIN PERSONNE p ON (pa.cdPays = p.cdPays)
WHERE dateNais IN (SELECT MIN(dateNais)
                   FROM PERSONNE
                   GROUP BY cdPays)
ORDER BY 3 DESC ;


-- R7 : Nombre de personnes de chaque pays du continent OCEANIE dont le nom français contient la
--      lettre A et se termine par la lettre E (on affichera aussi les pays sans personne)

SELECT nomFr as "Pays",
    COUNT(numPers) as "Nb. Personnes"
FROM PAYS pa
    LEFT JOIN PERSONNE p ON (pa.cdPays = p.cdPays)
WHERE UPPER(continent) = 'OCÉANIE'
    and UPPER(nomFr) like '%A%'
    and UPPER(nomFr) like '%E'
GROUP BY nomFr ;


--------------------------------------------------------------------------------


