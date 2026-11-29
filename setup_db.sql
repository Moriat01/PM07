USE master;
GO
-- ??????? ?????? ???? ? ??????, ???? ??? ????????
DROP DATABASE IF EXISTS pm07_v19;
GO
DROP LOGIN IF EXISTS admin;
DROP LOGIN IF EXISTS app_user;
DROP LOGIN IF EXISTS readonly;
GO

-- ??????? ??? ? ????
CREATE DATABASE pm07_v19;
GO
USE pm07_v19;
GO
CREATE LOGIN admin WITH PASSWORD = '********';
CREATE LOGIN app_user WITH PASSWORD = '********';
CREATE LOGIN readonly WITH PASSWORD = '********';
GO
CREATE USER admin FOR LOGIN admin;
CREATE USER app_user FOR LOGIN app_user;
CREATE USER readonly FOR LOGIN readonly;
GO
ALTER ROLE db_owner ADD MEMBER admin;
ALTER ROLE db_datareader ADD MEMBER app_user;
ALTER ROLE db_datawriter ADD MEMBER app_user;
ALTER ROLE db_datareader ADD MEMBER readonly;
GO

