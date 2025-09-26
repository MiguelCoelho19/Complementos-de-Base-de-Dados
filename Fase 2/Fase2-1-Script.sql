use STB_DB
go
set nocount on
go
insert into STB_DB.stb.school (name) values('Escola Fernando Pessoa')
insert into STB_DB.stb.school (name) values('Escola José Saramago')
insert into STB_DB.stb.school (name) values('Escola Eça de Queiros')
insert into STB_DB.stb.school (name) values('Escola de Bocage')

insert into STB_DB.stb.Department (departmentName) values ('DL')
insert into STB_DB.stb.Department (departmentName) values ('DA')

insert into STB_DB.stb.Scientific_Area(name) values ('Linguas')
insert into STB_DB.stb.Scientific_Area(name) values ('Artes')

insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description) values (3, 1, 'Linguas')
insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description) values (3, 2, 'Languages')
insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description) values (4, 1, 'Artes')
insert into STB_DB.stb.Scientific_Area_Translation(scientific_areaID, languagesID, description) values (4, 2, 'Art')



insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Português', 6, 3, 3)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Inglês', 3, 3, 3)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Frances', 3, 3, 3)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Matemática', 6, 2, 2)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Ciências', 6, 2, 2)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Físico-química', 6, 2, 2)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Educação Visual', 3, 4, 4)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('TIC', 3, 1, 1)
insert into STB_DB.stb.Subjects (subjectName, credits, scientific_areaID, departmentID) values ('Educação Física', 3, 4, 4)

insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (4, 1, 'Português')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (4, 2, 'Portuguese')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (5, 1, 'Inglês')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (5, 2, 'English')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (6, 1, 'Frances')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (6, 2, 'French')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (7, 1, 'Matemática')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (7, 2, 'Math')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (8, 1, 'Ciências')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (8, 2, 'Sciences')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (9, 1, 'Físico-química')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (9, 2, 'Physicochemical')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (10, 1, 'Educação Visual')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (10, 2, 'Visual Education')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (11, 1, 'TIC')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (11, 2, 'TIC')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (12, 1, 'Educação Física')
insert into STB_DB.stb.Subjects_Translation(subjectID, languagesID, description) values (12, 2, 'PE')

DECLARE @guardianID int,  @studentID int, @i int, @studentsAdded int, @year int, @myRand int, @addressId int, @randStudents int, @subjectId int, @subscriptionID int
DECLARE @P1 int, @P2 int, @P3 int
DECLARE @guardianIDTable table(GuardianID int)
DECLARE @studentIDTable table(StudentID int)
DECLARE @addressIDTable table(AddressID int)
DECLARE @subscriptionIDTable table(SubscriptionID int)

set @year=1960
set @studentsAdded=0

while(@year<=2020)-- de 1960 até 2020
begin
	if(@year!=2017 and @year!=2018 and @year!=2019) --excepto os anos 2017, 2018, 2019 estes já estam presentes na OldDataBase
	begin
		print @year
		insert into STB_DB.stb.SchoolYear (SchoolYear,Closed)
		values (@year,1)

		set @randStudents=FLOOR(RAND()*(2500-2000+1)+2000)-- alunos por adicionar [2000,2500]
		set @i=1
		while (@i<=@randStudents)
		begin
			set @i=@i+1
			set @studentsAdded=@studentsAdded+1
			set @myRand=FLOOR(RAND()*(5-1+1)+1)-- 5 tipos de guardians para gerar aleatoriamente
	
			if(@myRand=1)
			begin
				insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID)
				OUTPUT Inserted.GuardianID
				INTO @guardianIDTable
				values ('father', 'emailguardian' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45', 1, 3)
			end
			else if(@myRand=2)
			begin
				insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID)
				OUTPUT Inserted.GuardianID
				INTO @guardianIDTable
				values ('mother', 'emailguardian' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '43', 2, 5)
			end
			else if(@myRand=3)
			begin
				insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID)
				OUTPUT Inserted.GuardianID
				INTO @guardianIDTable
				values ('father', 'emailguardian' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '43', 3, 4)
			end
			else if(@myRand=4)
			begin
				insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID)
				OUTPUT Inserted.GuardianID
				INTO @guardianIDTable
				values ('mother', 'emailguardian' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '43', 4, 3)
			end
			else
			begin
				insert into STB_DB.stb.Guardian (kinshipGrain,email,guardianPassword,jobID,educationID)
				OUTPUT Inserted.GuardianID
				INTO @guardianIDTable
				values ('father', 'emailguardian' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '43', 5, 5)
			end
			select @guardianID=guardianID from @guardianIDTable
	
-------------------------------

			set @myRand=FLOOR(RAND()*(5-1+1)+1);-- 5 tipos de estudantes para gerar aleatoriamente
			if(@myRand=1)
			begin
				insert into STB_DB.stb.Students(studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout, freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup, reason, pstatus)
				OUTPUT Inserted.studentID
				INTO @studentIDTable
				values ('NameStudent'+convert(nvarchar(10),@studentsAdded), 'F', '2000-05-08', 'emailstudent' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45',	3, @guardianID,
				'LE3', 3, 2, 2, 2, 4, 5, 0, 1, 0, 16, 1, 3, 2, 0, 1, 1, 1, 'course', 'T')
			end
			else if(@myRand=2)
			begin
				insert into STB_DB.stb.Students(studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout, freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup, reason, pstatus)
				OUTPUT Inserted.studentID
				INTO @studentIDTable
				values ('NameStudent'+ convert(nvarchar(10),@studentsAdded), 'M', '1998-10-14', 'emailstudent' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45', 4, @guardianID,
				'LE3', 4, 2, 4, 3, 3, 3, 1, 0, 0, 10, 2, 1, 3, 1, 0, 0, 1, 'home', 'A')
			end
			else if(@myRand=3)
			begin
				insert into STB_DB.stb.Students(studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout, freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup, reason, pstatus)
				OUTPUT Inserted.studentID
				INTO @studentIDTable
				values ('NameStudent'+convert(nvarchar(10),@studentsAdded), 'F', '1999-03-24', 'emailstudent' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45', 5, @guardianID,
				'GT3', 5, 1, 5, 1, 2, 2, 1, 0, 0, 13, 2, 3, 4, 1, 1, 1, 0, 'other', 'T')
			end
			else if(@myRand=4)
			begin
				insert into STB_DB.stb.Students(studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout, freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup, reason, pstatus)
				OUTPUT Inserted.studentID
				INTO @studentIDTable
				values ('NameStudent'+convert(nvarchar(10),@studentsAdded), 'M', '2001-02-06', 'emailstudent' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45',	5, @guardianID,
				'GT3', 4, 1, 3, 4, 1, 1, 0, 1, 1, 4, 1, 1, 1, 1, 0, 1, 1, 'reputation', 'A')
			end
			else
			begin
				insert into STB_DB.stb.Students(studentName, sex, birthDate, email, studentPassword, schoolID, guardianID, famsize, health, walc, dalc, goout, freetime, famrel, romantic, internet, higher, absences, failures, studytime, traveltime, nursery, paid, activities, schoolsup, reason, pstatus)
				OUTPUT Inserted.studentID
				INTO @studentIDTable
				values ('NameStudent'+convert(nvarchar(10),@studentsAdded), 'F', '1997-04-05', 'emailstudent' + convert(nvarchar(10),@studentsAdded) + '@server.com', '12' + @studentsAdded + '45', 6, @guardianID,
				'GT3', 5, 3, 1, 5, 5, 4, 0, 1, 1, 0, 2, 3, 3, 0, 0, 1, 1, 'course', 'A')
			end
			select @studentID=studentID from @studentIDTable

-----------------------------
			insert into STB_DB.stb.Address (addressLine1, addressLine2, city, stateProvince, countryRegion, postalCode)
			OUTPUT Inserted.addressID
			INTO @addressIDTable
			select 'AddressLine S 1 ' + convert(nvarchar(100), @studentID)  addressLine1, 'AddressLine S 2 ' + convert(nvarchar(100), @studentID)  addressLine2,
			'City S' + convert(nvarchar(100), @studentID)  city, 'stateProvince S' + convert(nvarchar(100), @studentID)  stateProvince,  'countryRegion S' + convert(nvarchar(100), @studentID)  countryRegion, 
			'postalCode'  postalCode
			select @addressID=addressID from @addressIDTable

			insert into STB_DB.stb.Address_Students(studentID, addressID, Principal)
			values( @studentID, @addressID, 1)



			insert into STB_DB.stb.Address (addressLine1, addressLine2, city, stateProvince, countryRegion, postalCode)
			OUTPUT Inserted.addressID
			INTO @addressIDTable
			select 'AddressLine G 1 ' + convert(nvarchar(100), @guardianID)  addressLine1, 'AddressLine G 2 ' + convert(nvarchar(100), @guardianID)  addressLine2,
			'City G' + convert(nvarchar(100), @guardianID)  city, 'stateProvince G' + convert(nvarchar(100), @guardianID)  stateProvince,  'countryRegion G' + convert(nvarchar(100), @guardianID)  countryRegion, 
			'postalCode'  postalCode
			select @addressID=addressID from @addressIDTable

			insert into STB_DB.stb.Address_Guardian (GuardianID, addressID, Principal)
			values( @guardianID, @addressID, 1)
-------------------------


			set @subjectId=4
			while(@subjectId<=12)-- 9 disciplinas
			begin
				insert into STB_DB.stb.Closed_Subscriptions (SchoolYear, StudentID, SubjectId)
				OUTPUT Inserted.closed_subscriptionID
				INTO @subscriptionIDTable
				values (@year, @studentID,@subjectId)
				select @subscriptionID=SubscriptionID from @subscriptionIDTable


				set @P1=FLOOR(RAND()*(20-0+1)+0)--[0,20]
				set @P2=FLOOR(RAND()*(20-0+1)+0)
				set @P3=FLOOR(RAND()*(20-0+1)+0)
				insert into STB_DB.stb.Closed_Grades(closed_subscriptionID, P1, P2, P3)
				values(@subscriptionID, @P1, @P2, @P3)

				set @subjectId=@subjectId+1
			end			
--------------------------------

			

			delete from @subscriptionIDTable
			delete from @studentIDTable
			delete from @guardianIDTable
			delete from @addressIDTable
		end
	end
	
	set @year=@year+1
end