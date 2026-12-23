CREATE DATABASE RodoslovDB;

USE RodoslovDB;

CREATE TABLE rodoslov(
    id INTEGER IDENTITY(1,1) PRIMARY KEY,
    ime NVARCHAR(20),
    prezime NVARCHAR(20),
    majka INT FOREIGN KEY REFERENCES rodoslov(id),
    otac INT FOREIGN KEY REFERENCES rodoslov(id),
    pol NCHAR(1)
);

INSERT INTO rodoslov(ime, prezime, majka, otac, pol)
VALUES
    (N'Iva', N'Martinek', NULL, NULL, 'Z'),
    (N'Snezana', NULL, NULL, NULL, 'Z'),
    (N'Darko', NULL, NULL, NULL, 'M'),
    (N'Radmila', NULL, NULL, NULL, 'Z'),
    (N'Zora', NULL, NULL, NULL, 'Z'),
    (N'Jovan', NULL, NULL, NULL, 'M'),
    (N'Slavko', NULL, NULL, NULL, 'M'),
    (N'Jasmina', NULL, NULL, NULL, 'Z'),
    (N'Milan', NULL, NULL, NULL, 'M');

UPDATE rodoslov SET majka = 2, otac = 3 WHERE id = 1;
UPDATE rodoslov SET majka = 5, otac = 6 WHERE id IN (2, 4);
UPDATE rodoslov SET majka = 8, otac = 7 WHERE id IN (3, 9);

CREATE FUNCTION dbo.otac(@id INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT otac FROM rodoslov WHERE id = @id);
END;

CREATE FUNCTION dbo.majka(@id INT)
RETURNS INT
AS
BEGIN
    RETURN (SELECT majka FROM rodoslov WHERE id = @id);
END;

CREATE FUNCTION dbo.deca(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM rodoslov
    WHERE majka = @id OR otac = @id
);

CREATE FUNCTION dbo.braca(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM rodoslov
    WHERE pol = 'M' AND id <> @id
      AND (majka = dbo.majka(@id) OR otac = dbo.otac(@id))
);

CREATE FUNCTION dbo.sestre(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM rodoslov
    WHERE pol = 'Z' AND id <> @id
      AND (majka = dbo.majka(@id) OR otac = dbo.otac(@id))
);

CREATE FUNCTION dbo.baba(@id INT, @pol_roditelja NCHAR(1))
RETURNS INT
AS
BEGIN
    IF @pol_roditelja = 'M'
        RETURN dbo.majka(dbo.otac(@id));
    IF @pol_roditelja = 'Z'
        RETURN dbo.majka(dbo.majka(@id));
    RETURN NULL;
END;


CREATE OR ALTER FUNCTION dbo.deda(@id INT, @pol_roditelja NCHAR(1))
RETURNS INT
AS
BEGIN
    IF @pol_roditelja = 'M'
        RETURN dbo.otac(dbo.otac(@id));
    IF @pol_roditelja = 'Z'
        RETURN dbo.otac(dbo.majka(@id));
    RETURN NULL;
END;

CREATE FUNCTION dbo.stricevi(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM dbo.braca(dbo.otac(@id))
);

CREATE FUNCTION dbo.ujaci(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM dbo.braca(dbo.majka(@id))
);

CREATE FUNCTION dbo.tetke(@id INT)
RETURNS TABLE
AS
RETURN (
    SELECT * FROM dbo.sestre(dbo.otac(@id))
    UNION
    SELECT * FROM dbo.sestre(dbo.majka(@id))
);


--testiranja

SELECT * FROM rodoslov ORDER BY id;

SELECT dbo.otac(1) AS otac, dbo.majka(1) AS majka;
SELECT * FROM dbo.deca(2);
SELECT * FROM dbo.deca(5);
SELECT * FROM dbo.braca(3); 
SELECT * FROM dbo.sestre(2);

SELECT dbo.baba(1, 'M') AS baba_po_ocu, 
       dbo.baba(1, 'Z') AS baba_po_majci;
SELECT dbo.deda(1, 'M') AS deda_po_ocu, 
       dbo.deda(1, 'Z') AS deda_po_majci;

SELECT * FROM dbo.stricevi(1);
SELECT * FROM dbo.ujaci(1); 
SELECT * FROM dbo.tetke(1);

UPDATE rodoslov
SET prezime = N'Martinek'; --Dodala sam svima isto prezime
