use STB_DB
go
CREATE NONCLUSTERED INDEX IX_Closed_Subscriptions_SchoolYear ON stb.Closed_Subscriptions
	(
	SchoolYear
	) WITH( STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX IX_Closed_Grades_closed_subscriptionIDGrades ON stb.Closed_Grades
	(
	closed_subscriptionID,
	P1,
	P2,
	P3
	) WITH( STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO


--Este view obtem a taxa de crescimento desdo ano anterior, em relaçao ao crescimento da quantidade de alunos
create view stb.V_SchoolGrowthRatePerYear as 
select a.SchoolYear, round(((a.QtdAnoAtual-b.QtdAnoAnterior)/b.QtdAnoAnterior)*100,2) GrowthRate
from (
	select schoolYear, convert(float,COUNT(*)) QtdAnoAtual
	from STB_DB.stb.Closed_Subscriptions
	group by schoolYear
	) a
	inner join (
		select schoolYear, convert(float,COUNT(*)) QtdAnoAnterior
		from STB_DB.stb.Closed_Subscriptions
		group by schoolYear
	) b on a.SchoolYear-1=b.SchoolYear
	where a.SchoolYear between 1960 and 2016 or a.SchoolYear=2020
go
--select * from stb.V_SchoolGrowthRatePerYear
go


--Este view obtem a percentagem de alunos com notas finais >15 de todos os anos
create view stb.V_PercentOfHighGradesStudentsPerYear as
select c.[SchoolYear], round((Acima15/Total)*100 ,2) 'Percent'
from (
	select a.[SchoolYear], convert(float,COUNT(*)) Total
	from STB_DB.[stb].[Closed_Subscriptions] a
    inner join STB_DB.[stb].[Closed_Grades] b on a.[closed_subscriptionID]=b.[closed_subscriptionID]
	group by a.[SchoolYear]
) c inner join (
	select a.[SchoolYear], convert(float,COUNT(*)) Acima15
	from STB_DB.[stb].[Closed_Subscriptions] a
    inner join STB_DB.[stb].[Closed_Grades] b on a.[closed_subscriptionID]=b.[closed_subscriptionID]
	where b.p3>=15
	group by a.[SchoolYear]
) d on c.[SchoolYear]=d.[SchoolYear]
where c.SchoolYear between 1960 and 2016 or c.SchoolYear=2020
go
--select * from stb.V_PercentOfHighGradesStudentsPerYear
go


--Este view obtem a escola com a melhor nota final de todos os anos
create view stb.V_BestGradePerSchoolPerYear as
select f.SchoolYear, g.name, f.FinalAverageperYear
from (
	select  e.SchoolYear, max(FinalAverage) FinalAverageperYear
	from (
		select a.studentID, d.name, b.SchoolYear, round(avg((P1+P2+p3)/3),2) FinalAverage
		from STB_DB.[stb].[Students] a
		inner join STB_DB.[stb].[Closed_Subscriptions] b on b.StudentID=a.studentID
		inner join STB_DB.[stb].[Closed_Grades] c on b.closed_subscriptionID=c.closed_subscriptionID
		inner join STB_DB.[stb].[school] d on d.schoolId=a.schoolID
		group by a.studentID,d.name, b.SchoolYear
	) e
	group by e.SchoolYear
) f
inner join (
	select e.name, e.SchoolYear, max(FinalAverage) FinalAverageperSchoolperYear
	from (
		select a.studentID, d.name, b.SchoolYear, round(avg((P1+P2+p3)/3),2) FinalAverage
		from STB_DB.[stb].[Students] a
		inner join STB_DB.[stb].[Closed_Subscriptions] b on b.StudentID=a.studentID
		inner join STB_DB.[stb].[Closed_Grades] c on b.closed_subscriptionID=c.closed_subscriptionID
		inner join STB_DB.[stb].[school] d on d.schoolId=a.schoolID
		group by a.studentID,d.name, b.SchoolYear
	) e
	group by e.name, e.SchoolYear
) g on f.SchoolYear=g.SchoolYear and f.FinalAverageperYear=FinalAverageperSchoolperYear
where f.SchoolYear between 1960 and 2016 or f.SchoolYear=2020
go

--select * from stb.V_BestGradePerSchoolPerYear
