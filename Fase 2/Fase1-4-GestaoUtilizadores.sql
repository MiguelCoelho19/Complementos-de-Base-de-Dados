use STB_DB
go
-- Stored Procedure que permite o estudante aceder às suas notas de um ano de todas as disciplinas
-- Parametros: @Year			-> ano letivo das notas que o aluno quer aceder
--			   @Email			-> Email do aluno
--			   @studentPassword -> Password da conta do aluno
-- Verificaçoes:
--	 Só deixa aceder às notas do aluno se houver um aluno com esse email e password
create procedure stb.sp_SelectStudentGrades @Year int, @Email nvarchar(50), @studentPassword nvarchar(128)
as
begin
	set nocount on 
	declare @errorMessage nvarchar(200)
	declare @StudentID int=0
	select @StudentID=studentid from STB_DB.stb.students where Email=@Email and studentPassword=@studentPassword

	if(@StudentID>0)
	begin
		select c.studentID,c.studentName,d.subjectName, e.name, p1,p2,p3, convert(decimal(8,2),(p1+p2+p3)/3) grade 
		from STB_DB.stb.Closed_Grades A
		inner join STB_DB.stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
		inner join STB_DB.stb.Students c on b.studentid=c.studentID
		inner join STB_DB.stb.Subjects d on b.SubjectId=d.SubjectId
		inner join STB_DB.stb.school e on c.schoolID=e.schoolId
		where b.SchoolYear=@Year and c.studentID=@StudentID
	end 
	else
	begin
		set @errorMessage='Error: Email or password incorrect.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--Testes:
--	STB_DB.stb.sp_SelectStudentGrades 2017, 'Email1@student.com', 'Password1'



-- Stored Procedure que permite o encarregado de educacao aceder às notas do seu educando de um ano de todas as disciplinas
-- Parametros: @Year			-> ano letivo das notas que o encarregado de educacao quer aceder
--			   @Email			-> Email do encarregado de educacao
--			   @studentPassword -> Password da conta do encarregado de educacao
-- Verificaçoes:
--	 Só deixa aceder às notas do educando se houver um encarregado de educacao com esse email e password
create procedure stb.sp_SelectStudentGradesGuardian @Year int, @Email nvarchar(50), @guardianPassword nvarchar(128)
as
begin
	set nocount on 
	declare @errorMessage nvarchar(200)
	declare @StudentID int=0
	select @StudentID=studentid 
	from STB_DB.stb.students a
	inner join STB_DB.stb.Guardian b on a.guardianID=b.guardianID
	where b.Email=@Email and b.GuardianPassword=@guardianPassword

	if(@StudentID>0)
	begin
		select c.studentID,c.studentName,d.subjectName, e.name, p1,p2,p3, convert(decimal(8,2),(p1+p2+p3)/3) grade 
		from STB_DB.stb.Closed_Grades A
		inner join STB_DB.stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
		inner join STB_DB.stb.Students c on b.studentid=c.studentID
		inner join STB_DB.stb.Subjects d on b.SubjectId=d.SubjectId
		inner join STB_DB.stb.school e on c.schoolID=e.schoolId
		where b.SchoolYear=@Year and c.studentID=@StudentID
	end 
	else
	begin
		set @errorMessage='Error: Email or password incorrect.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--Teste:
--	exec STB_DB.stb.sp_SelectStudentGradesGuardian 2017, 'Email1', 'Password1'



-- Stored Procedure que permite o estudante ou o encarregado de educacao pedir para recuperar a sua password
-- Parametros: @Email -> Email do estudante ou do encarregado de educacao
-- Verificaçoes:
--	 Só deixa pedir para recuperar a password se houver um estudante ou encarregado de educacao com esse email
create procedure stb.sp_RequestRecoverPassword @Email nvarchar(50)
as
begin
	set nocount on 
	declare @errorMessage nvarchar(200), @StudentName nvarchar(60)
	if(exists(select studentID from STB_DB.stb.Students where email=@Email))
	begin
		update STB_DB.stb.Students set TokenPassword=NEWID(), TokenPasswordDateTime=getdate()
		from STB_DB.stb.Students a
		where studentID=(select studentID from STB_DB.stb.Students where email=@Email)

		insert into stb.Emails (studentID, DatetimeEmail, SubjectEmail, BodyEmail)
		select studentID, GETDATE(),'Recuperação de Password Estudante ' + studentName, 'Solicitou a Recuperação da Password do Estudante ' + studentName + ' com o Token ' + convert(nvarchar(50),TokenPassword) + '. O Token é valido por 1 hora'   
		from STB_DB.stb.Students where email=@Email
	end
	else
	begin
		if(exists(select guardianID from STB_DB.stb.Guardian where email=@Email))
		begin
			update STB_DB.stb.Guardian set TokenPassword=NEWID(), TokenPasswordDateTime=getdate()
			from STB_DB.stb.Guardian a
			where guardianID=(select guardianID from STB_DB.stb.Guardian where email=@Email)

			select @StudentName=studentname 
			from Students where guardianID=(select guardianID from STB_DB.stb.Guardian where email=@Email)

			insert into stb.Emails (guardianID, DatetimeEmail, SubjectEmail, BodyEmail)
			select guardianID, GETDATE(),'Recuperação de Password do Encarregado de Educação do estudante ' + @studentName, 'Solicitou a Recuperação da  Password do Encarregado de Educação do estudante ' + @studentName + ' com o Token ' +  convert(nvarchar(50),TokenPassword) + '. O Token é valido por 1 hora'   
			from STB_DB.stb.Guardian where email=@Email
		end 
		else
		begin
			set @errorMessage='Error: Email não encontrado.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
end
go
--Teste:
--	exec stb.sp_RequestRecoverPassword 'Email3@student.com'


-- Stored Procedure que permite o estudante ou o encarregado de educacao recuperar a sua password
-- Parametros: @Email	  -> Email do estudante ou do encarregado de educacao
--			   @Token	  -> Token que permite recuperar a password
--			   @Password1 -> Incersao da nova Password, 1
--			   @Password2 -> Incersao da nova Password, 2
-- Verificaçoes:
--	 Só deixa recuperar a password se houver um estudante ou encarregado de educacao com esse email
--								   se Token estiver correto e dentro da data limite
--								   se as duas incersoes da nova password forem iguais
create procedure stb.sp_RecoverPassword @Email nvarchar(50), @Token uniqueidentifier, @Password1 nvarchar(128), @Password2 nvarchar(128)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200),  @StudentName nvarchar(60)
	if(exists(select studentID from STB_DB.stb.Students where email=@Email))
	begin	--É Estudante
		if(exists(select studentID from STB_DB.stb.Students where email=@Email and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate()))
		begin
			if (@Password1=@Password2)
			begin
				update STB_DB.stb.Students set studentPassword=@Password1, TokenPassword=null, TokenPasswordDateTime=null
				from STB_DB.stb.Students a
				where studentID=(select studentID from STB_DB.stb.Students where email=@Email and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate())

				insert into stb.Emails (studentID, DatetimeEmail, SubjectEmail, BodyEmail)
				select guardianID, GETDATE(),'Alterção de Password do estudante ' + studentName, 'Efetuou a alteração da  Password do estudante ' + studentName
				from STB_DB.stb.Students where studentID=(select studentID from STB_DB.stb.Students where email=@Email and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate())

				print 'Password definida com sucesso'
			end
			else
			begin
				set @errorMessage='Error: Password1 diferente da Password2.'
				insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
				print @errorMessage
			end
		end
		else
		begin
			set @errorMessage='Error: Token incorreto ou expirado.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
	else
	begin
		if(exists(select guardianID from STB_DB.stb.Guardian where email=@Email))
		begin --É Guardian
			if(exists(select guardianid from STB_DB.stb.Guardian where email=@Email and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate()))
			begin
				if (@Password1=@Password2)
				begin
					update STB_DB.stb.Guardian set guardianPassword=@Password1, TokenPassword=null, TokenPasswordDateTime=null
					from STB_DB.stb.Guardian a
					where guardianid=(select guardianid from STB_DB.stb.Guardian where email=@Email and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate())

					select @StudentName=studentname 
					from Students where guardianID=(select guardianID from STB_DB.stb.Guardian where email=@Email  and TokenPassword=@Token and dateadd(hh,1,TokenPasswordDateTime)>getdate())

					insert into stb.Emails (guardianID, DatetimeEmail, SubjectEmail, BodyEmail)
					select guardianID, GETDATE(),'Alterção de Password do Encarregado de Educação do estudante ' + @studentName, 'Efetuou a alteração da Password do Encarregado de Educação do estudante ' + @studentName + '.'   
					from STB_DB.stb.Guardian where email=@Email and guardianPassword=@Password1

					print 'Password definida com sucesso'

				end
				else
				begin
					set @errorMessage='Error: Password1 diferente da Password2.'
					insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
					print @errorMessage
				end
			end
			else
			begin
				set @errorMessage='Error: Token incorreto ou expirado.'
				insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
				print @errorMessage
			end
		end
		else
		begin
			set @errorMessage='Error: Email não encontrado.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
end

go
--Teste:
--	exec stb.sp_RecoverPassword 'Email3@student.com','447C8C12-A4E9-467A-A37E-B2DB540F6728','x','x'



-- Stored Procedure que permite o estudante ou o encarregado de educacao alterar a sua password
-- Parametros: @Email		-> Email do estudante ou do encarregado de educacao
--			   @OldPassword -> Password antiga
--			   @Password1	-> Incersao da nova Password, 1
--			   @Password2	-> Incersao da nova Password, 2
-- Verificaçoes:
--	 Só deixa alterar a password se houver um estudante ou encarregado de educacao com esse email e password
--								 se as duas incersoes da nova password forem iguais
create procedure stb.sp_ChangePassword @Email nvarchar(50), @OldPassword nvarchar(128), @Password1 nvarchar(128), @Password2 nvarchar(128)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200),  @StudentName nvarchar(60)
	if(exists(select studentID from STB_DB.stb.Students where email=@Email and studentPassword=@OldPassword))
	begin	
		if (@Password1=@Password2)
		begin
			update STB_DB.stb.Students set studentPassword=@Password1
			from STB_DB.stb.Students a
			where studentID=(select studentID from STB_DB.stb.Students where email=@Email and studentPassword=@OldPassword)

			insert into stb.Emails (studentID, DatetimeEmail, SubjectEmail, BodyEmail)
			select guardianID, GETDATE(),'Alterção de Password do estudante ' + studentName, 'Efetuou a alteração da  Password do estudante ' + studentName
			from STB_DB.stb.Students where email=@Email and studentPassword=@Password1

			print 'Password definida com sucesso'
		end
		else
		begin
			set @errorMessage='Error: Password1 diferente da Password2.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
	else
	begin
		if(exists(select guardianID from STB_DB.stb.Guardian where email=@Email and guardianPassword=@OldPassword))
		begin 
			if (@Password1=@Password2)
			begin
				update STB_DB.stb.Guardian set guardianPassword=@Password1
				from STB_DB.stb.Guardian a
				where guardianid=(select guardianid from STB_DB.stb.Guardian where email=@Email and guardianPassword=@OldPassword)

				select @StudentName=studentname 
				from Students where guardianID=(select guardianID from STB_DB.stb.Guardian where email=@Email and guardianPassword=@Password1)

				insert into stb.Emails (guardianID, DatetimeEmail, SubjectEmail, BodyEmail)
				select guardianID, GETDATE(),'Alterção de Password do Encarregado de Educação do estudante ' + @studentName, 'Efetuou a alteração da Password do Encarregado de Educação do estudante ' + @studentName + '.'   
				from STB_DB.stb.Guardian where email=@Email and guardianPassword=@Password1

				print 'Password definida com sucesso'
			end
			else
			begin
				set @errorMessage='Error: Password1 diferente da Password2.'
				insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
				print @errorMessage
			end
		end
		else
		begin
			set @errorMessage='Error: Email ou Password Incorretos.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
end

go
--exec stb.sp_ChangePassword 'Email2@student.com','Password2','w','w'


