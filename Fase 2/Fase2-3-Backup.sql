ALTER DATABASE STB_DB SET RECOVERY FULL

BACKUP DATABASE STB_DB  TO  DISK = N'C:\2ano1semestre\CBD\Projeto 2F\STB_DB.bak' WITH FORMAT,NAME = N'STB_DB-Full Database Backup'

BACKUP DATABASE STB_DB  TO  DISK = N'C:\2ano1semestre\CBD\Projeto 2F\STB_DB_Diferencial.bak' WITH  DIFFERENTIAL ,  NAME = N'STB_DB-Diferencial Database Backup'