use STB_DB
go
alter procedure stb.sp_OpenYear (@SchoolYear int)
as
begin
	set nocount on
	declare @sql nvarchar(4000), @errorMessage nvarchar(200)
	Set transaction isolation level serializable 
	BEGIN TRAN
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
	COMMIT TRAN
end
go

----------------------------------------------------------------------------------------------------------------

alter procedure stb.sp_CloseYear (@SchoolYear int)
as
begin
	set nocount on
	declare @sql nvarchar(4000), @errorMessage nvarchar(200)
	Set transaction isolation level serializable 
	BEGIN TRAN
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
	commit tran
end
go

----------------------------------------------------------------------------------------------------------------

alter procedure stb.sp_InsertUpdateStudentGrade (@SchoolYear int, @StudentID int, @SubjectID int, @P1 int =null, @P2 int =null, @P3 int=null)
as
begin
	set nocount on
	declare @errorMessage nvarchar(200)
	declare @Current_SubscriptionID int
	Set transaction isolation level serializable 
	BEGIN TRAN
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
	commit tran
end