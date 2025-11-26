/* @ Code   : Pour SQL Server
@ Auteur : Patrick Saint-Louis 
@ Date   : 2025
*/

--2-CREATE THE PHYSICAL MODEL CODE (including TABLES, COLUMNS, ASSOCIATIONS, AND CARDINALITIES)
--2-CREER LE CODE DU MODELE PHYSIQUE (incluant des TABLES, COLONNES, ASSOCIATIONS ET CARDINALITES)
--Delete permanently the tables if they already exist
--Supprimer le table de maniere permanente si elles existent 
DROP TABLE IF EXISTS Affectation;
DROP TABLE IF EXISTS Inscription;
DROP TABLE IF EXISTS Cours_Semestre;
DROP TABLE IF EXISTS Etudiant;
DROP TABLE IF EXISTS Instructeur;
DROP TABLE IF EXISTS Code_Ville_Province;
DROP TABLE IF EXISTS Semestre;
DROP TABLE IF EXISTS Cours;

--Create table Cours (Course)
--Créer table Cours  
CREATE TABLE Cours (
    Code_Cours VARCHAR(20) PRIMARY KEY,
    Titre VARCHAR(45) NOT NULL,
    Description VARCHAR(255),
    Langue VARCHAR(45) DEFAULT 'Francais' NOT NULL 
    CONSTRAINT CHECK_Langue_Cours CHECK (Langue IN ('Francais', 'English')),
    Duree TINYINT NOT NULL CHECK (Duree IN (30, 60, 90))
);

--Create table Semestre (Semester)
--Créer table Semestre 
/* 
CREATE TABLE Semestre (
    ID_Semestre AS (Saison + CONVERT(VARCHAR(19), Date_Debut, 112)) PERSISTED PRIMARY KEY,
    Saison VARCHAR(15) NOT NULL CONSTRAINT CHECK_Saison_Semestre CHECK (Saison IN ('Hiver', 'Eté', 'Automne')),
    Annee AS (YEAR(Date_Debut)),
    Date_Debut DATE NOT NULL UNIQUE,
    Date_Fin DATE NOT NULL UNIQUE
);
*/

CREATE TABLE Semestre (
    ID_Semestre  AS (CONCAT(Saison, YEAR(Date_Debut))) PERSISTED PRIMARY KEY,
    Saison VARCHAR(15) NOT NULL CONSTRAINT CHECK_Saison_Semestre CHECK (Saison IN ('Hiver', 'Eté', 'Automne')),
    Annee AS (YEAR(Date_Debut)),
    Date_Debut DATE NOT NULL UNIQUE,
    Date_Fin DATE NOT NULL UNIQUE
);

--Create table Code_Ville_Province (Code_City_Province)
--Créer table Code_Ville_Province  
CREATE TABLE Code_Ville_Province (
    Code_Postal CHAR(6) PRIMARY KEY,
    Ville VARCHAR(15) NOT NULL,
    Province VARCHAR(80) DEFAULT 'Québec' NOT NULL
);

--Create table Instructeur (Instructor)
--Créer table Instructeur  
CREATE TABLE Instructeur (
    ID_Instructeur VARCHAR(20) PRIMARY KEY,
    Civilite VARCHAR(15),
    Prenom VARCHAR(80) NOT NULL,
    Nom VARCHAR(80) NOT NULL,
    Date_Naissance DATE NOT NULL,
    Telephone CHAR(12),
    Courriel VARCHAR(50) NOT NULL,
    Adresse VARCHAR(50) NOT NULL,
    Code_Postal CHAR(6) NOT NULL CONSTRAINT CHECK_Code_Postal_Instructeur CHECK (
      Code_Postal LIKE '[A-Z][0-9][A-Z][0-9][A-Z][0-9]'
    ),
    FOREIGN KEY (Code_Postal) REFERENCES Code_Ville_Province (Code_Postal)
);

--Create table Etudiant (Student)
--Créer table Etudiant  
CREATE TABLE Etudiant (
    ID_Etudiant VARCHAR(20) PRIMARY KEY,
    Civilite VARCHAR(15),
    Prenom VARCHAR(80) NOT NULL,
    Nom VARCHAR(80) NOT NULL,
    Date_Naissance DATE NOT NULL,
    Telephone CHAR(12),
    Courriel VARCHAR(50) NOT NULL,
    Adresse VARCHAR(50) NOT NULL,
    Code_Postal CHAR(6) NOT NULL CONSTRAINT CHECK_Code_Postal_Etudiant CHECK (
      Code_Postal LIKE '[A-Z][0-9][A-Z][0-9][A-Z][0-9]'
    ),
    FOREIGN KEY (Code_Postal) REFERENCES Code_Ville_Province (Code_Postal)
);

--Create table Cours_Semestre (Course_Semester)
--Créer table Cours_Semestre  
CREATE TABLE Cours_Semestre (
    ID_Cours_Offert VARCHAR(20) PRIMARY KEY,
    Code_Cours VARCHAR(20),
    FOREIGN KEY (Code_Cours) REFERENCES Cours (Code_Cours) ON DELETE SET NULL,
    ID_Semestre VARCHAR(27),
    FOREIGN KEY (ID_Semestre) REFERENCES Semestre (ID_Semestre) ON DELETE SET NULL
);

--Create table Inscription (Registration)
--Créer table Inscription  
CREATE TABLE Inscription (
    ID_Etudiant VARCHAR(20),
    FOREIGN KEY (ID_Etudiant) REFERENCES Etudiant (ID_Etudiant) ON DELETE CASCADE,
    ID_Cours_Offert VARCHAR(20),
    FOREIGN KEY (ID_Cours_Offert) REFERENCES Cours_Semestre (ID_Cours_Offert) ON DELETE CASCADE,
    Date_Inscription DATE
);

--Create table Affectation (Assignment)
--Créer table Affectation  
CREATE TABLE Affectation (
    ID_Instructeur VARCHAR(20),
    FOREIGN KEY (ID_Instructeur) REFERENCES Instructeur (ID_Instructeur) ON DELETE CASCADE,
    ID_Cours_Offert VARCHAR(20) UNIQUE,
    FOREIGN KEY (ID_Cours_Offert) REFERENCES Cours_Semestre (ID_Cours_Offert) ON DELETE CASCADE,
    Date_Attribution DATE NOT NULL
);

--Tables comments
--Commentaires sur les tables
EXEC sp_addextendedproperty 'MS_Description', 'Table Cours pour enregistrer des informations sur chaque cours', 'SCHEMA', 'dbo', 'TABLE', 'Cours';
EXEC sp_addextendedproperty 'MS_Description', 'Table Semestre pour enregistrer des informations sur chaque semestre', 'SCHEMA', 'dbo', 'TABLE', 'Semestre';
EXEC sp_addextendedproperty 'MS_Description', 'Table Code_Ville_Province pour enregistrer les villes et provinces qui correspondent à chaque code postal', 'SCHEMA', 'dbo', 'TABLE', 'Code_Ville_Province';
EXEC sp_addextendedproperty 'MS_Description', 'Table Instructeur pour enregistrer des informations sur chaque instructeur', 'SCHEMA', 'dbo', 'TABLE', 'Instructeur';
EXEC sp_addextendedproperty 'MS_Description', 'Table Etudiant pour enregistrer des informations sur chaque étudiant', 'SCHEMA', 'dbo', 'TABLE', 'Etudiant';
EXEC sp_addextendedproperty 'MS_Description', 'Table Cours_Semestre pour enregistrer des informations sur chaque groupe cours offert chaque semestre', 'SCHEMA', 'dbo', 'TABLE', 'Cours_Semestre';
EXEC sp_addextendedproperty 'MS_Description', 'Table Inscription pour enregistrer des informations sur chaque inscription d''un étudiant inscrit à un groupe cours offert par semestre', 'SCHEMA', 'dbo', 'TABLE', 'Inscription';
EXEC sp_addextendedproperty 'MS_Description', 'Table Affectation pour enregistrer des informations sur chaque affectation d''un groupe cours offert par semestre à instructeur', 'SCHEMA', 'dbo', 'TABLE', 'Affectation';


--1-MODIFY THE STRUCTURE OF THE PHYSICAL MODEL CODE (including TABLES, COLUMNS, ASSOCIATIONS, AND CARDINALITIES)
--1-MODIFIER LA STUCTURE DU DU MODELE PHYSIQUE (incluant des TABLES, COLONNES, ASSOCIATIONS ET CARDINALITES)   

--TABLE 1 Cours
--Add "Espanol" to the Check Constraint of "Langue"
--Ajouter Modify "Espanol" au Contrainte Check de "Langue"
ALTER TABLE Cours
DROP CONSTRAINT CHECK_Langue_Cours; 

ALTER TABLE Cours
ADD CONSTRAINT CHECK_Langue_Cours
CHECK (Langue IN('Francais','English', 'Espanol'));
-------------------------------------------------

--TABLE 2 Semestre
--Ajouter une contrainte verifiant que Date_Fin ulterieure a Date_Debut
--Add a constraint checking that Date_Fin greater than Date_Debut 
ALTER TABLE Semestre
ADD CONSTRAINT CHECK_Date_Fin 
CHECK (Date_Fin > Date_Debut);


--TABLE 3 Code_Ville_Province
--Add "Montreal" a the default value for Ville
--Ajouter "Montreal" comme valeur par defaut pour Ville
ALTER TABLE Code_Ville_Province
ADD CONSTRAINT DFT_Ville DEFAULT 'Montréal' FOR Ville ;



--TABLE 4 Instructeur
--Add a Check Constraint to validate Telephone using the format DDD-DDD-DDDD where D is a digit from 0 to 9
--Add a Check Constraint to validate Courriel using the format xxx@xxx.xx where x is an alphanumeric value  
--Ajouter une Contrainte Check pour valider Telephone suivant le format DDD-DDD-DDDD avec D comme chiffre de 0 à 9
--Ajouter une Contrainte Check pour valider Courriel suivant le format xxx@xxx.xx avec x comme une valeur alphanumerique
ALTER TABLE Instructeur
ADD CONSTRAINT CHECK_Telephone_Instructeur
CHECK (Telephone LIKE '[0-9][0-9][0-9]-[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]');

ALTER TABLE Instructeur
ADD CONSTRAINT CHECK_Courriel_Instructeur 
CHECK (Courriel LIKE '%@%.%' AND LEN(Courriel) - LEN(REPLACE(Courriel, '@', '')) = 1);
                             


--TABLE 5 Etudiant
--Delete Telephone permanently
--Add a Check Constraint to validate Courriel using the format xxx@xxx.xx where x is an alphanumeric value 
--Supprimer Telephone de maniere permanente
 --Ajouter une Contrainte Check pour valider Courriel suivant le format xxx@xxx.xx avec x comme une valeur alphanumerique
ALTER TABLE Etudiant
DROP COLUMN Telephone;

ALTER TABLE Etudiant
ADD CONSTRAINT CHECK_Courriel_Etudiant
CHECK (Courriel LIKE '%@%.%' AND LEN(Courriel) - LEN(REPLACE(Courriel, '@', '')) = 1);


--TABLE 6 Cours_Semestre
--Modify Table Comment to : 
--Modifier Commentaire de table par:
--'Table Cours_Semestre pour enregistrer le titre de chaque groupe cours offert à chaque semestre';
EXEC sp_updateextendedproperty 'MS_Description', 'Table Cours_Semestre pour enregistrer le titre de chaque groupe cours offert chaque semestre', 'SCHEMA', 'dbo', 'TABLE', 'Cours_Semestre';


--TABLE 7 Inscription
--Add a new column named Statut (Status) that must mandatory receive one of the values 'Inscrit-Actif', 'Inscrit-Inactif', and 'Désincrit' 
--Ajouter une nouvelle colonne nommée Statut qui doit obligatoirement recevoir l'une des valeurs 'Inscrit-Actif', 'Inscrit-Inactif', and 'Désincrit'
ALTER TABLE Inscription
ADD Statut VARCHAR(18) NOT NULL
CONSTRAINT CHECK_Inscription 
CHECK (Statut IN('Inscrit-Actif','Inscrit-Inactif', 'Désinscrit'))
DEFAULT 'Inscrit-Actif';


--TABLE 8 Affectation
--Rename Date_Attribution to Date_Affectation
--Renommer Date_Attribution par Date_Affectation
EXEC sp_rename 'Affectation.Date_Attribution', 'Date_Affectation', 'COLUMN';


--2-CONFIRM THE MODIDFICATIONS WERE APPLIED SUCCESSFULLY
--2-CONFIRMER L'APPLICATION REUSSIE DES MODIFICATIONS

--Show all user account tables to confirm the tables was successfully created
--Afficher toutes les tables de l'utilisateur pour confirmer la creation des tables 
SELECT table_name FROM information_schema.tables WHERE table_type = 'BASE TABLE' ORDER BY table_name ASC;

--Show the table columns
--Afficher les colonnes des tables
EXEC sp_columns Affectation;
EXEC sp_columns Inscription;
EXEC sp_columns Cours_Semestre;
EXEC sp_columns Etudiant;
EXEC sp_columns Instructeur;
EXEC sp_columns Code_Ville_Province;
EXEC sp_columns Semestre;
EXEC sp_columns Cours;

--Show info about the column integrity constraints
--Afficher les informations sur des contraintes d'integrité des colonnes
SELECT TABLE_NAME, CONSTRAINT_NAME, COLUMN_NAME 
FROM INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE 
WHERE TABLE_NAME IN (SELECT table_name FROM information_schema.tables WHERE table_type = 'BASE TABLE');


--Show the table comments
--Afficher les commentaires des table
SELECT objname AS table_name, value AS comments
FROM fn_listextendedproperty('MS_Description', 'SCHEMA', 'dbo', 'TABLE', NULL, NULL, NULL);
