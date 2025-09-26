use STB_DB
go
-- Media de notas por escola de um ano letivo 
create procedure stb.sp_SelectAvgGradesofSchoolYearperSchool @Year int
as
begin
	select school, convert(decimal(8,2), avg(grade)) Grade
	from (
		select school, year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2017 student-BD]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2018 student-BD]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2019 student-BD]
		union all
		select school, year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2017 student-CBD]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2018 student-CBD]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2019 student-CBD]
		union all
		select school, year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2017 student-MAT1]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2018 student-MAT1]
		union all
		select school,year, ((p1+p2+p3)/3) grade from OldDataBase.dbo.[2019 student-MAT1]
	) a
	where a.year=@Year
	group by school
	
	select school, convert(decimal(8,2),avg(grade)) Grade
	from (
		select d.name school, (p1+p2+p3)/3 grade 
		,p1,p2,p3
		from STB_DB.stb.Closed_Grades A
		inner join STB_DB.stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
		inner join STB_DB.stb.Students c on b.studentid=c.studentID
		inner join STB_DB.stb.school d on c.schoolID=d.schoolId
		where b.SchoolYear=@Year 
	) a
	group by school

end
go
--stb.sp_SelectAvgGradesofSchoolYearperSchool 2017


-- Media de notas por escola de um ano letivo e periodo
create procedure stb.sp_SelectAvgGradesofSchoolYearandPeriodperSchool @Year int, @Period int
as
begin
	select *
	into #OldDataBaseGrades
	from (
		select school, year, p1,p2,p3  from OldDataBase.dbo.[2017 student-BD]
		union all
		select school,year,  p1,p2,p3  grade from OldDataBase.dbo.[2018 student-BD]
		union all
		select school,year,  p1,p2,p3  grade from OldDataBase.dbo.[2019 student-BD]
		union all
		select school, year, p1,p2,p3  grade from OldDataBase.dbo.[2017 student-CBD]
		union all
		select school,year,  p1,p2,p3  grade from OldDataBase.dbo.[2018 student-CBD]
		union all
		select school,year,  p1,p2,p3  grade from OldDataBase.dbo.[2019 student-CBD]
		union all
		select school, year,  p1,p2,p3  grade from OldDataBase.dbo.[2017 student-MAT1]
		union all
		select school,year, p1,p2,p3  grade from OldDataBase.dbo.[2018 student-MAT1]
		union all
		select school,year,  p1,p2,p3  grade from OldDataBase.dbo.[2019 student-MAT1]
	) a
	if (@Period=1)
		select school,convert(decimal(8,2),avg(p1)) Grade from #OldDataBaseGrades where year=@Year group by school
	if (@Period=2)
		select school,convert(decimal(8,2),avg(p2)) Grade from #OldDataBaseGrades where year=@Year group by school
	if (@Period=3)
		select school,convert(decimal(8,2),avg(p1)) Grade from #OldDataBaseGrades where year=@Year group by school

	drop table #OldDataBaseGrades
	
	select d.name school,p1,p2,p3
	into #NewDataBaseGrades
	from STB_DB.stb.Closed_Grades A
	inner join STB_DB.stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
	inner join STB_DB.stb.Students c on b.studentid=c.studentID
	inner join STB_DB.stb.school d on c.schoolID=d.schoolId
	where b.SchoolYear=@Year 

	if (@Period=1)
		select school,convert(decimal(8,2),avg(p1)) Grade from #NewDataBaseGrades group by school
	if (@Period=2)
		select school,convert(decimal(8,2),avg(p2)) Grade from #NewDataBaseGrades group by school
	if (@Period=3)
		select school,convert(decimal(8,2),avg(p1)) Grade from #NewDataBaseGrades group by school

	drop table #NewDataBaseGrades
end
go
--stb.sp_SelectAvgGradesofSchoolYearandPeriodperSchool 2019,2

-- Total de alunos de uma escola de um ano letivo
create procedure stb.sp_SelectTotalStudentsperSchool @Year int, @School nvarchar(50)
as
begin
	select *
	into #OldDataBaseStudentCount
	from (
		select school, year, count(*) StudentCount from OldDataBase.dbo.[2017 student-BD] group by school ,year
		union all
		select school,year, count(*)  StudentCount from OldDataBase.dbo.[2018 student-BD] group by school,year
		union all
		select school,year, count(*) StudentCount from OldDataBase.dbo.[2019 student-BD] group by school,year

	) a

	select Year,school,StudentCount from #OldDataBaseStudentCount where year=@Year and school=@School

	drop table #OldDataBaseStudentCount
	
	select d.SchoolYear, d.School ,count(*)
	from (
		select distinct a.studentID, a.SchoolYear, c.name school
		from STB_DB.stb.Closed_Subscriptions a
		inner join STB_DB.stb.Students b on a.studentid=b.studentID
		inner join STB_DB.stb.school c on b.schoolID=c.schoolId
		where a.SchoolYear=@Year and c.name=@School
	) d
	group by d.SchoolYear, d.School
end
go
--stb.sp_SelectTotalStudentsperSchool 2019, 'GP'