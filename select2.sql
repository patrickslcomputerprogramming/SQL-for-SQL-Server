--1
--Quels sont tous les étudiants inscrits au semestre Ete 2022 et qui ont un statut Inscrit-Actif ? 
SELECT e.id_etudiant, e.prenom, e.nom, i.id_cours_offert, 
FORMAT(i.date_inscription, 'MMMM, dd yyyy') 
FROM etudiant e
INNER JOIN inscription i ON e.id_etudiant = i.id_etudiant
WHERE i.id_cours_offert LIKE '___-E22%'
AND i.statut = 'Inscrit-Actif'
ORDER BY prenom, nom ASC;

--2
--Quels sont les cours qui n'ont reçu aucune inscription de la part des étudiants ? 
SELECT * 
FROM cours_semestre cs
LEFT JOIN inscription i
ON cs.id_cours_offert = i.id_cours_offert
WHERE i.id_cours_offert IS NULL;


SELECT * 
FROM cours_semestre
WHERE id_cours_offert NOT IN (
    SELECT DISTINCT(id_cours_offert)
    FROM inscription);

--3
--Quels sont tous les cours enseignés par l'instructeur identifié au numéro d'identification suivant : « JANEROE20001010DF ». 
SELECT i.id_instructeur, i.prenom, i.nom, a.id_cours_offert 
FROM instructeur i
INNER JOIN affectation a
ON i.id_instructeur = a.id_instructeur
WHERE i.id_instructeur = 'JANEROE20001010DF';

--4
--Combien d'étudiants sont inscrits à chacun des cours offerts dans les enregistrements actuels de la table « inscription » et qui n'ont donc pas un statut « Désinscrit » ?
SELECT id_cours_offert, 
COUNT(id_cours_offert) AS "nombre d'étudiant inscrits"
FROM inscription
WHERE statut != 'Désinscrit'
GROUP BY id_cours_offert
ORDER BY COUNT(id_cours_offert) DESC;

--5
--Combien de cours ont été effectués par chaque instructeur ? 
SELECT id_instructeur, 
COUNT(id_cours_offert) AS "nombre de cours enseignés"
FROM affectation
GROUP BY id_instructeur
ORDER BY COUNT(id_cours_offert) ASC;


SELECT a.id_instructeur, i.prenom, i.nom, 
COUNT(a.id_cours_offert) AS "nombre de cours enseignés"
FROM affectation a
INNER JOIN instructeur i ON i.id_instructeur = a.id_instructeur
GROUP BY a.id_instructeur, i.prenom, i.nom
ORDER BY COUNT(a.id_cours_offert) ASC;

--6
--Quel est pour chaque langue de cours, le nombre de code cours (COUNT) qui lui est associé, la durée moyenne (AVG) et la durée totale (SUM) de ces cours ?
SELECT langue, 
COUNT(code_cours) AS "Nombre de Cours", 
AVG(CAST(duree AS DECIMAL(10,2))) AS "Durée Moyenne des Cours",
SUM(duree) AS "Durée Totale des Cours"
FROM COURS
GROUP BY langue
ORDER BY SUM(duree) ASC;

--7
--Quel est le nombre de cours suivi par chaque étudiant ? 
SELECT i.id_etudiant, e.prenom, e.nom, COUNT(i.id_cours_offert) AS "Nombre de cours suivis"
FROM etudiant e
INNER JOIN inscription i ON e.id_etudiant = i.id_etudiant
WHERE i.statut != 'Désinscrit'
GROUP BY i.id_etudiant, e.prenom, e.nom
ORDER BY COUNT(i.id_cours_offert) DESC;

--8
--Quel est le plus grand nombre de cours suivis par un même étudiant ?
SELECT MAX(course_count) 
FROM (
    SELECT COUNT(id_cours_offert) AS course_count
    FROM inscription
    WHERE statut != 'Désinscrit'
    GROUP BY id_etudiant
) AS course_counts;

--9
--Quel est l'étudiant qui a suivi le plus grand nombre de cours ? 
SELECT i.id_etudiant, e.prenom, e.nom, 
COUNT(i.id_cours_offert) AS "Nombre de cours suivi"
FROM etudiant e
INNER JOIN inscription i ON e.id_etudiant = i.id_etudiant
WHERE i.statut != 'Désinscrit'
GROUP BY i.id_etudiant, e.prenom, e.nom
HAVING COUNT(i.id_cours_offert) = (
    SELECT MAX(course_count) 
    FROM (
        SELECT COUNT(id_cours_offert) AS course_count
        FROM inscription
        WHERE statut != 'Désinscrit'
        GROUP BY id_etudiant
    ) AS course_counts
);

--Ou

SELECT id_etudiant, prenom, nom,
COUNT(id_cours_offert) AS "Nombre de cours suivi"
FROM (
    SELECT e.id_etudiant, e.prenom, e.nom, i.id_cours_offert
    FROM etudiant e
    INNER JOIN inscription i ON e.id_etudiant = i.id_etudiant
    WHERE i.statut != 'Désinscrit'
) AS student_courses
GROUP BY id_etudiant, prenom, nom
HAVING COUNT(id_cours_offert) = (
    SELECT MAX(course_count) 
    FROM (
        SELECT COUNT(id_cours_offert) AS course_count
        FROM inscription
        WHERE statut != 'Désinscrit'
        GROUP BY id_etudiant
    ) AS course_counts
);