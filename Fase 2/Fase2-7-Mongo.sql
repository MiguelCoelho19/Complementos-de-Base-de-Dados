select top 10 g.guardianID, c.studentName, b.SchoolYear, s.subjectName, cast(p1 as decimal) as p1, cast(p2 as decimal) as p2, cast(p3 as decimal) as p3,  cast((p1+p2+p3)/3 as decimal ) as grade 
from STB_DB.stb.Closed_Grades a
inner join STB_DB.stb.Closed_Subscriptions b on a.closed_subscriptionID=b.closed_subscriptionID
inner join STB_DB.stb.Students c on b.studentId=c.studentID
inner join STB_DB.stb.Subjects s on b.SubjectId = s.subjectID
inner join STB_DB.stb.Guardian g on c.guardianID=g.guardianID
order by g.guardianID
FOR JSON auto