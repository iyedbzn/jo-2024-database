/*==============================================================*/
/* Nom de SGBD :  ORACLE Version 11g                            */
/* Date de cr�ation :  14/05/2025 10:42:58                      */
/*==============================================================*/


drop table ACHAT cascade constraints;

drop table DEPARTEMENT cascade constraints;

drop table DISCIPLINE cascade constraints;

drop table EPREUVE cascade constraints;

drop table PANIER cascade constraints;

drop table SITE cascade constraints;

drop table TYPESITE cascade constraints;

drop table ATHLETE cascade constraints;

drop table PARTICIPATIONJO cascade constraints;

/*==============================================================*/
/* Table : PANIER                                               */
/*==============================================================*/
create table PANIER 
(
   cdpanier             INTEGER              not null,
   libPanier            VARCHAR2(60)         not null,
   constraint PK_PANIER primary key (cdpanier)
);

/*==============================================================*/
/* Table : TYPESITE                                             */
/*==============================================================*/
create table TYPESITE 
(
   numTpSite            INTEGER              not null,
   libTpSite            VARCHAR2(60)         not null,
   constraint PK_TYPESITE primary key (numTpSite)
);

/*==============================================================*/
/* Table : DEPARTEMENT                                          */
/*==============================================================*/
create table DEPARTEMENT 
(
   cdDpt                CHAR(3)              not null,
   nomDpt               VARCHAR2(60)         not null,
   constraint PK_DEPARTEMENT primary key (cdDpt)
);

/*==============================================================*/
/* Table : SITE                                                 */
/*==============================================================*/
create table SITE 
(
   cdSite               CHAR(3)              not null,
   cdDpt                CHAR(3)              not null,
   numTpSite            INTEGER              not null,
   nomSite              VARCHAR2(60)         not null,
   arrond               INTEGER             
      constraint CKC_ARROND_SITE check (arrond is null or (arrond between 1 and 20)),
   longitude            NUMBER(11,8),
   latitude             NUMBER(11,8),
   constraint PK_SITE primary key (cdSite),
   constraint FK_SITE_ASSOCIATI_TYPESITE foreign key (numTpSite)
         references TYPESITE (numTpSite),
   constraint FK_SITE_ASSOCIATI_DEPARTEM foreign key (cdDpt)
         references DEPARTEMENT (cdDpt)
);

/*==============================================================*/
/* Table : DISCIPLINE                                           */
/*==============================================================*/
create table DISCIPLINE 
(
   cdDiscip             CHAR(4)              not null,
   libDiscipFr          VARCHAR2(60)         not null,
   libDiscipAn          VARCHAR2(60)         not null,
   constraint PK_DISCIPLINE primary key (cdDiscip)
);

/*==============================================================*/
/* Table : EPREUVE                                              */
/*==============================================================*/
create table EPREUVE 
(
   cdSite               CHAR(3)              not null,
   numEpr               INTEGER              not null,
   cdpanier             INTEGER              not null,
   cdDiscip             CHAR(4)              not null,
   nomEpr               VARCHAR2(60)         not null,
   phase                VARCHAR2(60)         not null,
   genreEpr             CHAR(1)              not null
      constraint CKC_GENREEPR_EPREUVE check (genreEpr in ('M','W','O','X')),
   typeEpr              CHAR(5)              not null
      constraint CKC_TYPEEPR_EPREUVE check (typeEpr in ('ATH','HATH','TEAM','HTEAM','COUP','HCOUP')),
   dateDeb              DATE,
   dateFin              DATE,
   tarif                NUMBER(6,2),
   tarifR               NUMBER(6,2),
   constraint PK_EPREUVE primary key (cdSite, numEpr),
   constraint FK_EPREUVE_REGROUPER_PANIER foreign key (cdpanier)
         references PANIER (cdpanier),
   constraint FK_EPREUVE_ORGANISER_SITE foreign key (cdSite)
         references SITE (cdSite),
   constraint FK_EPREUVE_ASSOCIATI_DISCIPLI foreign key (cdDiscip)
         references DISCIPLINE (cdDiscip),
   CONSTRAINT ckc_date_epreuve CHECK (dateFin >= dateDeb)
);

/*==============================================================*/
/* Table : ACHAT                                                */
/*==============================================================*/
create table ACHAT 
(
   numPers              INTEGER              not null,
   cdSite               CHAR(3)              not null,
   numEpr               INTEGER              not null,
   dateAchat            DATE                 not null,
   nbBil                INTEGER,
   nbBilTR              INTEGER,
   modeReglt            CHAR(3)              not null
      constraint CKC_MODEREGLT_ACHAT check (modeReglt in ('CB','CHQ','ESP')),
   constraint PK_ACHAT primary key (cdSite, numPers, numEpr, dateAchat),
   constraint FK_ACHAT_EFFECTUER_PERSONNE foreign key (numPers)
         references PERSONNE (numPers),
   constraint FK_ACHAT_ASSOCIATI_EPREUVE foreign key (cdSite, numEpr)
         references EPREUVE (cdSite, numEpr)
);

-- Partie 3. Modification du script de création de la base.

/*==============================================================*/
/* Table : ATHLETE                                                */
/*==============================================================*/

/*
a) Compléter le script précédemment généré (JO_Partie1_2_3_Nom1_Nom2.sql ) en
   ajoutant (dans le bon ordre) les commandes de création des tables ATHLETE et
   PARTICIPATIONJO : 
*/

/*
La table ATHLETE sera créée à partir de la table JO2024.ATHLETE_IMPORT en ne
récupérant que les données utiles (renommer les colonnes comme souhaité) et pour le
genre, on décodera ‘Female’ en ‘F’ et ‘Male’ en ‘M’.
*/

CREATE TABLE ATHLETE as (
    SELECT  numero as numAth,
        cdPays,
        cdNation as cdnation, 
        nom as nomAth, 
        prenom as pnomAth, 
        DECODE(genre,'Female','F','Male','M') as genreAth,
        birth_date as dateNais
    FROM JO2024.ATHLETE_IMPORT
    WHERE cdNation is not null
        AND cdPays is not null
);



/*
mettre les attributs not null comme dans le MPD et mettre le bon typage
*/

ALTER TABLE ATHLETE MODIFY (
    numAth INTEGER not null,
    cdPays CHAR(3) not null,
    cdnation CHAR(3) not null,
    nomAth VARCHAR2(50) not null,
    pnomAth VARCHAR2(50) not null,
    genreAth CHAR(1) not null,
    dateNais DATE 
);


/* 
Appliquer ensuite (ALTER TABLE) l’intégrité référentielle pour la table ATHLETE en
utilisant la directive ON DELETE CASCADE / ON DELETE SET NULL, là où cela
semble judicieux.
*/

ALTER TABLE ATHLETE ADD (
    CONSTRAINT pk_athlete PRIMARY KEY (numAth),
    
    CONSTRAINT fk_cdnation FOREIGN KEY (cdnation)
        REFERENCES PAYS (cdPays)
        ON DELETE SET NULL,
        
    CONSTRAINT fk_cdPays FOREIGN KEY (cdPays)
        REFERENCES PAYS (cdPays)
        ON DELETE SET NULL   
);

/*
La table PARTICIPATIONJO sera créée vide (comme les précédentes) avec les
contraintes nécessaires pour mettre en place l’intégrité référentielle,
*/

CREATE TABLE PARTICIPATIONJO (
    numAth INTEGER not null,
    cdSite CHAR(3) not null,
    numEpr INTEGER not null,
    
    CONSTRAINT pk_participationjo PRIMARY KEY (numAth, cdSite, numEpr),
    
    CONSTRAINT fk_participation_athlete FOREIGN KEY (numAth)
        REFERENCES ATHLETE (numAth)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_participation_epreuve FOREIGN KEY (cdSite, numEpr)
        REFERENCES EPREUVE (cdSite, numEpr)
        ON DELETE CASCADE
);

/*
b) Compléter le script en ajoutant la commande permettant de créer une colonne virtuelle
dureeEp (donnant la durée de l’épreuve en nombre de jours) dans la table EPREUVE.
*/

ALTER TABLE EPREUVE ADD 
dureeEP GENERATED ALWAYS AS (dateFin - dateDeb) VIRTUAL ;

-- c) Compléter encore le script en ajoutant :

-- • Une contrainte de domaine de votre choix (ayant un intérêt) : ALTER TABLE
--> intérêt : s'assurer qu'un tarif d'épreuve ne soit jamais négatif (ce qui est logique économiquement)
ALTER TABLE EPREUVE ADD
    CONSTRAINT ck_tarif_positif CHECK (tarif >= 0) ;
    
-- • BONUS : Ajouter les index (CREATE INDEX) sur
-- Les clés étrangères des tables PERSONNE, EPREUVE, ATHLETE et PARTICIPATIONJO

CREATE INDEX fk_prsn_pays ON PERSONNE(cdPays);

CREATE INDEX fk_epreuve_associati_discipli ON EPREUVE(cdDiscip);
CREATE INDEX fk_epreuve_regrouper_panier ON EPREUVE(cdpanier);

CREATE INDEX fk_cdnation ON ATHLETE(cdnation);
CREATE INDEX fk_cdPays ON ATHLETE(cdPays);

CREATE INDEX fk_participation_athlete ON PARTICIPATIONJO(numAth);
CREATE INDEX fk_participation_epreuve ON PARTICIPATIONJO(cdSite, numEpr);

-- Le nom des sites
CREATE INDEX index_nomSite ON SITE(nomSite);

-- Les noms-prénoms des athlètes
CREATE INDEX index_nom_pnom_athlete ON ATHLETE(nomAth, pnomAth);

-- Le nom des épreuves.
CREATE INDEX index_nomEpr ON EPREUVE(nomEpr);
