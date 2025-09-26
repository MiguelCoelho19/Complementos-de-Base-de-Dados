use master
go
create database STB_DB

on primary
(
	name = STB_DataBase,
	filename = N'c:\sql_d\STB_primary.mdf', 
	size = 50MB,
	filegrowth = 1024KB
),

filegroup fgStudent
(
	name = dados_student,
	filename = N'c:\sql_d\STB_Student.ndf', 
	size = 50MB,
	filegrowth = 1024KB
),

filegroup fgGuardian
(
	name = dados_guardian,
	filename = N'c:\sql_d\STB_Guardian.ndf', 
	size = 50MB,
	filegrowth = 1024KB
),

filegroup fgSubscriptionGrades
(
	name = dados_subscriptionGrades,
	filename = N'c:\sql_d\STB_SubscriptionGrades.ndf',
	size = 50MB,
	filegrowth = 1024KB
),
filegroup fgOther
(
	name = dados_scientificArea,
	filename = N'c:\sql_d\STB_Other.ndf', 
	size = 50MB,
	filegrowth = 1024KB
)

log on
(
	name = dados_log,
	filename = N'c:\sql_d\STB_log.ldf',
	size = 50MB,
	filegrowth = 10%
)
go






