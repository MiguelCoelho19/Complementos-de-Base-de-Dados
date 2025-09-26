USE [STB_DB]
GO
CREATE ROLE [Adminstradores]
go
CREATE ROLE KeyUserGP
go
CREATE ROLE GP
go

--gerir informaçao relacionada com os estudantes e encarregados de educaçao
grant delete, insert, select, update on [stb].[address] to [adminstradores]
GO
grant delete, insert, select, update on [stb].Address_Guardian to [adminstradores]
GO
grant delete, insert, select, update on [stb].Address_Students to [adminstradores]
GO
grant delete, insert, select, update on [stb].Closed_Grades to [adminstradores]
GO
grant delete, insert, select, update on [stb].Emails to [adminstradores]
GO
grant delete, insert, select, update on [stb].Errors to [adminstradores]
GO
grant delete, insert, select, update on [stb].Guardian to [adminstradores]
GO
grant delete, insert, select, update on [stb].Students to [adminstradores]
GO
grant delete, insert, select, update on [stb].Closed_Subscriptions to [adminstradores]
GO

--gerir informaçao relacionada com a escola
grant delete, insert, select, update on [stb].Department to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Education to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Education_Translation to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Job to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Job_Translation to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Languages to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].school to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].SchoolYear to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Scientific_Area to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Scientific_Area_Translation to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].SchoolYear to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Subjects to [adminstradores],KeyUserGP
GO
grant delete, insert, select, update on [stb].Subjects_Translation to [adminstradores],KeyUserGP
GO


--view relacionados com uma escola
create view [stb].V_Closed_GradesGP as
select a.* 
from [stb].Closed_Grades a 
inner join [stb].Closed_Subscriptions  b on a.closed_subscriptionID=b.closed_subscriptionID
inner join [stb].students  c on b.studentID=c.studentID
inner join [stb].school  d on c.schoolID=d.schoolID
where d.name='GP'
go

create view [stb].V_Closed_SubscriptionsGP as
select a.* 
from [stb].Closed_Subscriptions a 
inner join [stb].students  b on b.studentID=a.studentID
inner join [stb].school  c on c.schoolID=b.schoolID
where c.name='GP'
go

create view [stb].V_StudentsGP as
select a.* 
from [stb].Students a 
inner join [stb].school  b on b.schoolID=a.schoolID
where b.name='GP'
go

create view [stb].V_GuardianGP as
select a.* 
from [stb].Guardian a 
inner join [stb].students  b on b.guardianID=a.guardianID
inner join [stb].school  c on c.schoolID=b.schoolID
where c.name='GP'
go

create view [stb].V_address_dos_studentsGP as
select a.* 
from [stb].[address] a 
inner join [stb].address_students  b on a.addressID=b.addressID
inner join [stb].students  c on b.studentID=c.studentID
inner join [stb].school  d on c.schoolID=d.schoolID
where d.name='GP'
go

create view [stb].V_address_dos_GuardianGP as
select a.* 
from [stb].[address] a 
inner join [stb].Address_Guardian  b on a.addressID=b.addressID
inner join [stb].Guardian  c on b.GuardianID=c.guardianID
inner join [stb].students  d on c.guardianID=d.guardianID
inner join [stb].school  e on d.schoolID=e.schoolID
where e.name='GP'
go

create view [stb].V_address_GuardianGP as
select a.* 
from [stb].Address_Guardian a 
inner join [stb].Guardian  b on a.GuardianID=b.guardianID
inner join [stb].students  c on b.guardianID=c.guardianID
inner join [stb].school  d on c.schoolID=d.schoolID
where d.name='GP'
go

create view [stb].V_address_StudentsGP as
select a.* 
from [stb].Address_Students a 
inner join [stb].students  b on a.studentID=b.studentID
inner join [stb].school  c on b.schoolID=c.schoolID
where c.name='GP'
go

create view [stb].V_emails_StudentsGP as
select a.* 
from [stb].Emails a 
inner join [stb].students  b on a.studentID=b.studentID
inner join [stb].school  c on b.schoolID=c.schoolID
where c.name='GP'
go

create view [stb].V_emails_GuardianGP as
select a.* 
from [stb].Emails a 
inner join [stb].Guardian  b on a.GuardianID=b.guardianID
inner join [stb].students  c on b.guardianID=c.guardianID
inner join [stb].school  d on c.schoolID=d.schoolID
where d.name='GP'
go

--gerir(sem eliminar) informaçao relacionada com uma escola
grant select, update, insert on [stb].V_Closed_GradesGP to KeyUserGP
GO
grant select, update, insert on [stb].V_Closed_SubscriptionsGP to KeyUserGP
GO
grant select, update, insert on [stb].V_StudentsGP to KeyUserGP
GO
grant select, update, insert on [stb].V_GuardianGP to KeyUserGP
GO
grant select, update, insert on [stb].V_address_dos_studentsGP to KeyUserGP
GO
grant select, update, insert on [stb].V_address_dos_GuardianGP to KeyUserGP
GO
grant select, update, insert on [stb].V_address_StudentsGP to KeyUserGP
GO
grant select, update, insert on [stb].V_address_GuardianGP to KeyUserGP
GO
grant select, update, insert on [stb].V_emails_StudentsGP to KeyUserGP
GO
grant select, update, insert on [stb].V_emails_GuardianGP to KeyUserGP
GO

------------------------------------------------

--gerir informaçao relacionada com os estudantes, inscrições e notas da escola
grant select, update, insert, delete on [stb].V_Closed_GradesGP to GP
GO
grant select, update, insert, delete on [stb].V_Closed_SubscriptionsGP to GP
GO
grant select, update, insert, delete on [stb].V_StudentsGP to GP
GO