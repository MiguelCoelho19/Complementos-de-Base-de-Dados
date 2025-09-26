use STB_DB
go

-- Stored Procedure responsavel por Abrir o ano letivo
-- Parametro: @SchoolYear -> ano por abrir
-- Verificaçoes:
--	 Só deixa abrir o ano se não tiver sido aberto o mesmo ano
--						  se não houver algum ano ainda aberto
create procedure stb.sp_OpenYear (@SchoolYear int)
as
begin
	set nocount on
	declare @sql nvarchar(4000), @errorMessage nvarchar(200)
	if (not exists(select * from stb.SchoolYear where SchoolYear=@SchoolYear))
	begin
		if (not exists(select * from stb.SchoolYear where closed=0))
		begin
			insert into stb.SchoolYear values (@SchoolYear,0)

			set @sql='create table stb.Current_Subscriptions(Current_subscriptionID int primary key identity(1,1) not null,SchoolYear int not null foreign key(SchoolYear) references stb.SchoolYear(SchoolYear),	StudentID int not null  foreign key(StudentID) references stb.Students(StudentID),'
			set @sql=@sql + 'SubjectId int not null  foreign key(SubjectId) references stb.Subjects(SubjectId)) on fgSubscriptionGrades'
			exec(@sql)

			set @sql='create table stb.Current_Grades(Current_gradesID int primary key identity(1,1) not null,Current_subscriptionID int foreign key(Current_subscriptionID) references stb.Current_Subscriptions(Current_subscriptionID),	P1 int,	P2 int,	P3 int) on fgSubscriptionGrades' 
			exec(@sql)

			print 'Year created sucessfully.'
		end
		else
		begin
			set @errorMessage='Error: Attempt to open one year when there exists one year already opened.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end 
	end
	else
	begin
		set @errorMessage='Error: Attempt to open one year already opened.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--Testes:
--	stb.sp_OpenYear 2019
--	stb.sp_OpenYear 2020
--	stb.sp_OpenYear 2021



-- Stored Procedure responsavel por Fechar o ano letivo
-- Parametro: @SchoolYear -> ano por fechar
-- Verificaçoes:
--	 Só deixa fechar o ano se o mesmo ano estiver aberto
create procedure stb.sp_CloseYear (@SchoolYear int)
as
begin
	set nocount on
	declare @sql nvarchar(4000), @errorMessage nvarchar(200)
	if (exists(select * from stb.SchoolYear where SchoolYear=@SchoolYear and closed=0))
	begin
		insert into stb.Closed_Subscriptions(SchoolYear, StudentID, SubjectId)
		select SchoolYear, StudentID, SubjectId from stb.Current_Subscriptions where SchoolYear=@SchoolYear

		insert into stb.Closed_Grades(closed_subscriptionID, P1, P2, P3)
		select a.closed_subscriptionID, c.p1, c.p2, c.p3
		from stb.Closed_Subscriptions a
		inner join stb.Current_Subscriptions b on a.StudentID=b.StudentID and a.SubjectId=b.SubjectId
		inner join stb.Current_grades c on b.Current_subscriptionID=b.Current_subscriptionID

		drop table stb.Current_grades
		drop table stb.Current_Subscriptions

		update stb.SchoolYear set closed=1 where SchoolYear=@SchoolYear
		print 'Ano fechado com sucesso.'
	end
	else
	begin
		set @errorMessage='Error: Attempt to close one year not opened.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--Testes:
--	stb.sp_CloseYear 2019
--	stb.sp_CloseYear 2021
--	stb.sp_CloseYear 2020



-- Stored Procedure responsavel por inscrever um aluno num ano letivo numa certa disciplina
-- Parametros: @SchoolYear -> ano onde o aluno é inscrito
--			   @StudentID  -> ID do aluno por inscrever
--			   @SubjectID  -> ID da disciplina onde o aluno é inscrito
-- Verificaçoes:
--	 Só deixa inscrever o aluno se o ano estiver aberto e existir
--								se o estudante existe e se a disciplina existe
--								se o estudante não estiver inscrito naquela disciplina
create procedure stb.sp_InsertStudentSubscription (@SchoolYear int, @StudentID int, @SubjectID int)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200)
	if (exists(select * from stb.SchoolYear where SchoolYear=@SchoolYear and closed=0))
	begin
		if (exists(select * from stb.students where StudentID=@StudentID) and exists(select * from stb.subjects where SubjectID=@SubjectID))
		begin
			if (not exists(select * from stb.Current_Subscriptions where StudentID=@StudentID and SubjectID=@SubjectID))
			begin
				insert into stb.Current_Subscriptions values (@SchoolYear, @StudentID, @SubjectID)
				print 'Inscrição efetuada com sucesso.'
			end
			else
			begin
				set @errorMessage='Error: Attempt to insert one subscription already existing.'
				insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
				print @errorMessage
			end
		end
		else
		begin
			set @errorMessage='Error: Attempt to insert one subscription of a nonexisting student or subject.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
	else
	begin
		set @errorMessage='Error: Attempt to insert one subscription in a non opened year.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
GO
--Teste:
--	stb.sp_OpenYear 2021
--	stb.sp_InsertStudentSubscription 2019, 2, 1
--	stb.sp_InsertStudentSubscription 2000, 2, 1
--	stb.sp_InsertStudentSubscription 2021, 10000, 1
--	stb.sp_InsertStudentSubscription 2021, 2, 100
--	stb.sp_InsertStudentSubscription 2021, 2, 1



-- Stored Procedure responsavel por atualizar ou inserir a nota de um aluno num ano letivo numa certa disciplina
-- Parametros: @SchoolYear -> ano onde o aluno é inscrito
--			   @StudentID  -> ID do aluno por inscrever
--			   @SubjectID  -> ID da disciplina onde o aluno é inscrito
--			   @P1		   -> Nota do 1º Periodo
--			   @P2		   -> Nota do 2º Periodo
--			   @P3		   -> Nota do 3º Periodo
-- Verificaçoes:
--	 Só deixa atualizar ou inseriruma as notas se o ano estiver aberto e existir
--											   se houver uma subscriçao com do aluno na disciplina
--											   se as notas forem de 0 a 20
create procedure stb.sp_InsertUpdateStudentGrade (@SchoolYear int, @StudentID int, @SubjectID int, @P1 int =null, @P2 int =null, @P3 int=null)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200)
	declare @Current_SubscriptionID int
	if (exists(select * from stb.SchoolYear where SchoolYear=@SchoolYear and closed=0))
	begin
		if (exists(select * from stb.Current_Subscriptions where StudentID=@StudentID and SubjectID=@SubjectID))
		begin
			if(@P1>=0 and @P1<=20 and @P2>=0 and @P2<=20 and @P3>=0 and @P3<=20)
			begin
				if (exists(select * from stb.Current_Subscriptions a inner join stb.Current_Grades b on a.Current_subscriptionID=b.Current_subscriptionID where a.SchoolYear=@SchoolYear and a.StudentID=@StudentID and a.SubjectId=@SubjectID))
				begin
					update stb.Current_Grades set P1=@P1, P2=@P2, P3=@P3
					from stb.Current_Subscriptions a
					inner join stb.Current_Grades b on a.Current_subscriptionID=b.Current_subscriptionID
					where a.SchoolYear=@SchoolYear and a.StudentID=@StudentID and a.SubjectId=@SubjectID
					print 'Nota atualizada com sucesso.'
				end
				else
				begin
					select @Current_SubscriptionID=Current_SubscriptionID from stb.Current_Subscriptions where StudentID=@StudentID and SubjectID=@SubjectID 
					insert into stb.Current_Grades (Current_SubscriptionID,p1, p2, p3) values  (@Current_SubscriptionID,@P1,@P2,@P3)
					print 'Nota inserida com sucesso.'
				end
			end 
			else
			begin
				set @errorMessage='Error: Grades must be between 0 and 20.'
				insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
				print @errorMessage
			end
		end
		else
		begin
			set @errorMessage='Error: Attempt to update Grades in a non existing subscription.'
			insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
			print @errorMessage
		end
	end
	else
	begin
		set @errorMessage='Error: Attempt to update Grades in a non opened year.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
GO
--Testes:
--	stb.sp_InsertUpdateStudentGrade 2021, 2, 1, 20, 20, 20
--	stb.sp_InsertUpdateStudentGrade 2021, 2, 1, 19, 20, 20


-- Stored Procedure responsavel por devolver o total de alunos inscritos no ano aberto e no ultimo ano com inscriçoes 
--			e a sua taxa de crescimento
-- Verificaçoes:
--	 Só devolve se um ano estiver aberto
create procedure stb.sp_SelectStudentSubscriptions
as
begin
	declare @CurrentSchoolYear int, @CurrentYearSubscription int, @LastYearSubscription int, @errorMessage nvarchar(200)

	if (exists(select * from stb.SchoolYear where closed=0))
	begin
		select top 1 @CurrentSchoolYear=SchoolYear from stb.Current_Subscriptions
		select @CurrentYearSubscription=count(*) from stb.Current_Subscriptions
		select @LastYearSubscription=isnull(count(*),0) from stb.Closed_Subscriptions where SchoolYear=(select max(Schoolyear) from stb.Closed_Subscriptions)

		if(@LastYearSubscription>0)
			select @CurrentYearSubscription 'Current Year Subscriptions', @LastYearSubscription 'Last Year Subscription',  convert(decimal(8,2),convert(float,@CurrentYearSubscription)/convert(float,@LastYearSubscription)*100) 'GrowthRate' 
		else
			select @CurrentYearSubscription 'Current Year Subscriptions', @LastYearSubscription 'Last Year Subscription',  100 'GrowthRate' 
	end
	else
	begin
		set @errorMessage='Error: No year is opened.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--Testes:
--	stb.sp_SelectStudentSubscriptions



-- Stored Procedure responsavel por devolver a media das notas por escola num determinado ano e no ano anterior
--			e a sua taxa de crescimento
-- Parametros: @SchoolYear -> ano por analizar
-- Verificaçoes:
--	 Só devolve se o ano e o seu anterior estivem fechados e existirem
create procedure stb.sp_SelectGradeAverage (@SchoolYear int)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200), @PreviousSchoolYear int
	set @PreviousSchoolYear=@SchoolYear-1
	if (exists(select * from stb.SchoolYear where SchoolYear=@SchoolYear and closed=1) and exists(select * from stb.SchoolYear where SchoolYear=@PreviousSchoolYear and closed=1))
	begin
		select a.name, a.AvgYear, b.AvgPreviousYear, (a.AvgYear/b.AvgPreviousYear)*100 'GrowthRate'
		from (
			select d.name,avg((a.p1+a.p2+a.p3)/3) AvgYear 
			from stb.Closed_Grades a
			inner join stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
			inner join stb.students c on b.StudentID=c.studentID
			inner join stb.school d on c.schoolID=d.schoolId
			where b.SchoolYear=@SchoolYear
			group by d.name
		) a
		inner join (
			select d.name,avg((a.p1+a.p2+a.p3)/3) AvgPreviousYear 
			from stb.Closed_Grades a
			inner join stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
			inner join stb.students c on b.StudentID=c.studentID
			inner join stb.school d on c.schoolID=d.schoolId
			where b.SchoolYear=@PreviousSchoolYear
			group by d.name
		) b on a.name=b.name
	end
	else
	begin
		set @errorMessage='Error: ' + convert(nvarchar(4),@SchoolYear) + ' and ' + convert(nvarchar(4),@PreviousSchoolYear) +  ' are not closed or were not opened.'
		insert into stb.Errors(SQLServerUser, ErrorDescription, DatetimeError) values (SYSTEM_USER,@errorMessage,getdate())
		print @errorMessage
	end
end
go
--stb.sp_SelectGradeAverage 2019