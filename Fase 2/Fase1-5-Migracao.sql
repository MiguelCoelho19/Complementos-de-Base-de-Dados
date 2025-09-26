use STB_DB
go
--Tabela Languages
insert into STB_DB.stb.Languages (Name, abbreviartion) values ('Português','PT')
insert into STB_DB.stb.Languages (Name, abbreviartion) values ('Inglês','EN')
go

--Tabela Education:ok
insert into STB_DB.stb.Education (Numeric, Description) values(0,'none')
insert into STB_DB.stb.Education (Numeric, Description) values(1,'primary education (4th grade)')
insert into STB_DB.stb.Education (Numeric, Description) values(2,'5th to 9th grade')
insert into STB_DB.stb.Education (Numeric, Description) values(3,'secondary education')
insert into STB_DB.stb.Education (Numeric, Description) values(4,'higher education')
go

--Tabela Job
insert into STB_DB.stb.Job (nominal)
select distinct fjob from OldDataBase.dbo.[2017 student-BD]
union 
select distinct mjob from OldDataBase.dbo.[2017 student-BD]
go

--Tabela Job_Translation
insert into STB_DB.stb.Job_Translation (jobID, languagesID, description)
select jobId, 2,nominal from STB_DB.stb.Job

insert into STB_DB.stb.Job_Translation (jobID, languagesID, description)
select  1,1,'Em casa'
union 
select  2,1,'Saude'
union 
select  3,1,'Outro'
union 
select  4,1,'Servicos'
union 
select  5,1,'Professor'
go

--Tabela Education_Traslation
insert into STB_DB.stb.Education_Translation(educationID, languagesID, description)
select educationID, 2, description from STB_DB.stb.Education

insert into STB_DB.stb.Education_Translation (educationID, languagesID, description)
select  1,1,'Nenhuma'
union 
select  2,1,'Educacao Primaria (4º ano)'
union 
select  3,1,'5º a 9º ano'
union 
select  4,1,'Educacao Secundaria'
union 
select  5,1,'Educacao Superior'





--Tabela Guardian
insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID, Student_Number)
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email', 'password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2017 student-BD] a
inner join STB_DB.stb.Job b on a.Mjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Mother'
union all
select  guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2017 student-BD] a
inner join STB_DB.stb.Job b on a.Fjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Father'
union all
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', 1, 1, a.Student_Number
from OldDatabase.dbo.[2017 student-BD] a
where a.guardian='Other'
union all
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email', 'password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2018 student-BD] a
inner join STB_DB.stb.Job b on a.Mjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Mother'
union all
select  guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2018 student-BD] a
inner join STB_DB.stb.Job b on a.Fjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Father'
union all
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', 1, 1, a.Student_Number
from OldDatabase.dbo.[2018 student-BD] a
where a.guardian='Other'
union all
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email', 'password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2019 student-BD] a
inner join STB_DB.stb.Job b on a.Mjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Mother'
union all
select  guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', b.jobid, c.educationid, a.Student_Number
from OldDatabase.dbo.[2019 student-BD] a
inner join STB_DB.stb.Job b on a.Fjob=b.nominal 
inner join STB_DB.stb.education c on a.Medu=c.Numeric 
where a.guardian='Father'
union all
select guardian, 'email' + convert(nvarchar(100),student_number) +'@guardian.com' 'email','password' + convert(nvarchar(100),student_number) 'password', 1, 1, a.Student_Number
from OldDatabase.dbo.[2019 student-BD] a
where a.guardian='Other'

--Tabela School
insert into STB_DB.stb.school (name)
Select distinct school from OldDatabase.dbo.[2017 student-BD]
union
Select distinct school from OldDatabase.dbo.[2018 student-BD]
union
Select distinct school from OldDatabase.dbo.[2019 student-BD]


--Tabela Students
insert into STB_DB.stb.Students (studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout,freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup,	reason, pstatus, Student_Number)
select 'Name' + convert(nvarchar(100),a.student_number)  Name, sex, Birth_Date,
'Email' + convert(nvarchar(100),a.student_number)+'@student.com'  Email,  'Password' + convert(nvarchar(100),a.student_number)  Password, c.schoolID, b.guardianID, famsize, health, walc, dalc, goout,freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup,	reason, pstatus, a.Student_Number
from OldDatabase.dbo.[2017 student-BD] a
inner join STB_DB.stb.school c on a.school=c.name
inner join STB_DB.stb.Guardian b on a.Student_Number=b.student_number
union all
select 'Name' + convert(nvarchar(100),a.student_number)  Name, sex, Birth_Date,
'Email' + convert(nvarchar(100),a.student_number)+'@student.com'  Email,  'Password' + convert(nvarchar(100),a.student_number)  Password, c.schoolID, b.guardianID, famsize, health, walc, dalc, goout,freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup,	reason, pstatus, a.Student_Number
from OldDatabase.dbo.[2018 student-BD] a
inner join STB_DB.stb.school c on a.school=c.name
inner join STB_DB.stb.Guardian b on a.Student_Number=b.student_number
union all
select 'Name' + convert(nvarchar(100),a.student_number)  Name, sex, Birth_Date,
'Email' + convert(nvarchar(100),a.student_number)+'@student.com'  Email,  'Password' + convert(nvarchar(100),a.student_number)  Password, c.schoolID, b.guardianID, famsize, health, walc, dalc, goout,freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup,	reason, pstatus, a.Student_Number
from OldDatabase.dbo.[2019 student-BD] a
inner join STB_DB.stb.school c on a.school=c.name
inner join STB_DB.stb.Guardian b on a.Student_Number=b.student_number
go
ALTER TABLE STB_DB.stb.Guardian DROP COLUMN Student_Number
go

--Tabelas Department/Scientific_Area/Subjects
insert into STB_DB.stb.Department (departmentName) values ('DSI')
insert into STB_DB.stb.Department (departmentName) values ('DMAT')

insert into STB_DB.stb.Scientific_Area (name) values ('Informática')
insert into STB_DB.stb.Scientific_Area (name) values ('Matematica')

insert into STB_DB.stb.subjects (subjectName, credits,scientific_areaID, departmentid) values ('Base de Dados',6,1,1)
insert into STB_DB.stb.subjects (subjectName, credits,scientific_areaID, departmentid) values ('Complementos de Base de Dados',6,1,1)
insert into STB_DB.stb.subjects (subjectName, credits,scientific_areaID, departmentid) values ('Matematica 1',6,2,2)
go

--Tabela subjects_Translation 
insert into STB_DB.stb.subjects_Translation(subjectid, languagesID, description)
select subjectid,1, subjectName from STB_DB.stb.subjects
insert into STB_DB.stb.subjects_Translation(subjectid, languagesID, description)
select  1,2,'DataBases'
union 
select  2,2,'Database Complements'
union 
select  3,2,'Math 1'

--Tabela Scientific_Area_Translation 
insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description)
select scientific_areaID,1, name from STB_DB.stb.Scientific_Area
insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description)
select  1,2,'Information Technology'
union 
select  2,2,'Math'

--Tabela Address dos Students
insert into STB_DB.stb.Address (addressLine1, addressLine2, city, stateProvince, countryRegion, postalCode,studentID)
select 'AddressLine S 1 ' + convert(nvarchar(100),studentID)  addressLine1, 'AddressLine S 2 ' + convert(nvarchar(100),studentID)  addressLine2,
'City S' + convert(nvarchar(100),studentID)  city, 'stateProvince S' + convert(nvarchar(100),studentID)  stateProvince,  'countryRegion S' + convert(nvarchar(100),studentID)  countryRegion, 
'postalCode' + convert(nvarchar(100),studentID)  postalCode,studentID
from STB_DB.stb.Students
go

--Tabela Address_Students
insert into STB_DB.stb.Address_Students (studentID, addressID, Principal)
select a.addressID,b.studentID,1
from STB_DB.stb.Address a
inner join STB_DB.stb.Students b on a.studentID=b.studentID
go

--Tabela Address dos Guardians
insert into STB_DB.stb.Address (addressLine1, addressLine2, city, stateProvince, countryRegion, postalCode,guardianID)
select 'AddressLine G 1 ' + convert(nvarchar(100),guardianID)  addressLine1, 'AddressLine G 2 ' + convert(nvarchar(100),guardianID)  addressLine2,
'City G' + convert(nvarchar(100),guardianID)  city, 'stateProvince G' + convert(nvarchar(100),guardianID)  stateProvince,  'countryRegion G' + convert(nvarchar(100),guardianID)  countryRegion, 
'postalCode' + convert(nvarchar(100),guardianID)  postalCode,guardianID
from STB_DB.stb.Guardian
go

--Tabela Address_Guardian
insert into STB_DB.stb.Address_Guardian (guardianID, addressID, Principal)
select b.guardianID,a.addressID,1
from STB_DB.stb.Address a
inner join STB_DB.stb.Guardian b on a.guardianID=b.guardianID
go 

ALTER TABLE STB_DB.stb.Address	DROP COLUMN studentId, guardianID
go

--Tabela SchoolYear
insert into STB_DB.stb.SchoolYear (SchoolYear,Closed)
select '2017', 1
union all
select '2018', 1
union all
select '2019', 1


--Tabela Closed_Subscription 
insert into STB_DB.stb.Closed_Subscriptions (SchoolYear, StudentID,SubjectId )
select a.Year,b.studentid,1
from OldDataBase.dbo.[2017 student-BD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,2
from OldDataBase.dbo.[2017 student-CBD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,3
from OldDataBase.dbo.[2017 student-MAT1] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,1
from OldDataBase.dbo.[2018 student-BD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,2
from OldDataBase.dbo.[2018 student-CBD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,3
from OldDataBase.dbo.[2018 student-MAT1] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all 
select a.Year,b.studentid,1
from OldDataBase.dbo.[2019 student-BD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,2
from OldDataBase.dbo.[2019 student-CBD] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number
union all
select a.Year,b.studentid,3
from OldDataBase.dbo.[2019 student-MAT1] a
inner join STB_DB.stb.students b on a.Student_Number=b.Student_Number


--Table Closes_Grades
insert into STB_DB.stb.Closed_Grades (closed_subscriptionID, P1, P2, P3)
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2017 student-BD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2017 and a.SubjectId=1
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2017 student-CBD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2017 and a.SubjectId=2
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2017 student-MAT1] c on b.Student_Number=c.Student_Number
where a.schoolyear=2017 and a.SubjectId=3
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2018 student-BD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2018 and a.SubjectId=1
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2018 student-CBD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2018 and a.SubjectId=2
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2018 student-MAT1] c on b.Student_Number=c.Student_Number
where a.schoolyear=2018 and a.SubjectId=3
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2019 student-BD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2019 and a.SubjectId=1
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2019 student-CBD] c on b.Student_Number=c.Student_Number
where a.schoolyear=2019 and a.SubjectId=2
union all
select closed_subscriptionID, c.p1, c.p2, c.p3 
from STB_DB.stb.Closed_Subscriptions A
inner join STB_DB.stb.students b on a.studentid=b.studentid
inner join OldDataBase.dbo.[2019 student-MAT1] c on b.Student_Number=c.Student_Number
where a.schoolyear=2019 and a.SubjectId=3
go

ALTER TABLE STB_DB.stb.Students DROP COLUMN Student_Number
go