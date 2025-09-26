use STB_DB
go
create schema stb 
go

-- name			 -> Nome da lingua
-- abbreviartion -> Abreviatura da lingua
create table stb.Languages(
	languagesID int primary key identity(1,1) not null,
	name nvarchar(500) not null,
	abbreviartion nvarchar(10)
) on fgOther

-- numeric	   -> Codigo do tipo de educacao
-- description -> Significado do codigo
create table stb.Education(
	educationID int primary key identity(1,1) not null,
	numeric int not null,
	description varchar(250)
) on fgGuardian

-- nominal -> Tipo de trabalho
create table stb.Job(
	jobID int primary key identity(1,1) not null,
	nominal varchar(50) not null
)on fgGuardian

-- addressLine1  -> Informaçao sobre a morada
-- addressLine2  -> Informaçao sobre a morada
-- city			 -> Informaçao sobre a morada
-- stateProvince -> Informaçao sobre a morada
-- countryRegion -> Informaçao sobre a morada
-- postalCode	 -> Informaçao sobre a morada
-- studentId	 -> ID do morador desta morada caso seja um aluno
-- guardianID	 -> ID do morador desta morada caso seja um encarregado de educaçao
create table stb.Address(
	addressID int primary key identity(1,1) not null,
	addressLine1 nvarchar(100) not null,
	addressLine2 nvarchar(100),
	city nvarchar(30) not null,
	stateProvince nvarchar(50) not null,
	countryRegion nvarchar(50) not null,
	postalCode nvarchar(15) not null,
	studentId int null,
	guardianID int
)on fgStudent

-- departmentName	  -> Nome do Departamento
-- departmentIDParent -> ID do Departamento Superior
create table stb.Department(
	departmentID int primary key identity(1,1) not null,
	departmentName varchar(50) not null,
	departmentIDParent int
) on fgOther

-- name -> Nome da area cientifica
create table stb.Scientific_Area(
	scientific_areaID int primary key identity(1,1) not null,
	name nvarchar(50),
)on fgOther

-- subjectName		 -> Nome da disciplina
-- credits			 -> Creditos da disciplina
-- scientific_areaID -> ID da area cientifica onde esta disciplina pertence
-- departmentID		 -> ID do departamento onde esta disciplina pertence
create table stb.Subjects(
	subjectID int primary key identity(1,1) not null,
	subjectName nvarchar(50) not null,
	credits int not null,
	scientific_areaID int not null,
	foreign key(scientific_areaID) references stb.Scientific_Area(scientific_areaID)
	on delete cascade on update cascade,
	departmentID int not null,
	foreign key(departmentID) references stb.Department(departmentID)
	on delete cascade on update cascade
) on fgOther

-- subjectID   -> ID da area cientifica por traduzir
-- languagesID -> ID da lingua para traduzir
-- description -> Traduçao
create table stb.Subjects_Translation(
	subject_translation int primary key identity(1,1) not null,
	subjectID int not null,
	foreign key(subjectID) references stb.Subjects(subjectID)
	on delete cascade on update cascade,
	languagesID int not null,
	foreign key(languagesID) references stb.Languages(languagesID),
	description nvarchar(100) not null
) on fgOther

-- kinshipGrain			 -> Tipo de relaçao do encarregado de educaçao com o seu educando
-- email				 -> Email do encarregado de educaçao
-- guardianPassword		 -> Password da conta do encarregado de educaçao
-- jobID				 -> ID do tipo de trabalho do encarregado de educaçao
-- educationID			 -> ID do tipo de educaçao do encarregado de educaçao
-- TokenPassword		 -> Token que o encarregado de educaçao tem de devolver para recuperar a password
-- TokenPasswordDateTime -> Data e hora de quando o encarregado de educaçao pediu para recuperar a password
-- Student_Number		 -> Numero do seu educando
create table stb.Guardian(
	guardianID int primary key identity(1,1) not null,
	kinshipGrain nvarchar(50) not null,
	email nvarchar(60) not null,
	guardianPassword nvarchar(128) not null,
	jobID int not null,
	foreign key(jobID) references stb.Job(jobID)
	on delete cascade on update cascade,
	educationID int not null,
	TokenPassword uniqueidentifier,
	TokenPasswordDateTime datetime,
	Student_Number int not null,
	foreign key(educationID) references stb.Education(educationID)
	on delete cascade on update cascade
)on fgGuardian

create table stb.school(
	schoolId int primary key identity(1,1) not null,
	name nvarchar(50)not null
)on fgOther

-- studentName			 -> Nome do estudante
-- sex					 -> Sexo do estudante
-- birthDate			 -> Data de nascimento do estudante
-- email				 -> Email do estudante
-- studentPassword		 -> Password da conta do estudante
-- schoolID				 -> Escola do estudante
-- guardianID			 -> ID do encarregado de educaçao do estudante
-- famsize				 -> Tamanho da familia do estudante
-- health				 -> Tipo do estado economico do estudante
-- walc					 -> Consumo de álcool do estudante no fim de semana
-- dalc					 -> Consumo de álcool do estudante nos dias de semana
-- goout				 -> Frequencia de saidas com amigos
-- freetime				 -> Tempo livre depois da escola
-- famrel				 -> Qualidade de relacionamento com a famila
-- romantic				 -> Se o aluno está num relaciomento
-- internet				 -> Se o aluno tem acesso à internet em casa
-- higher				 -> Se o aluno quer tirar um ensino superior
-- absences				 -> Faltas escolares do aluno
-- failures				 -> Quantidade de anos chunbados
-- studytime			 -> Tempo de estudo semanal
-- traveltime			 -> Tempo gasto em transportes de casa a escola
-- nursery				 -> Se o aluno atendeu alguma vez à infermaria escolar
-- paid					 -> Se o aluno pagou para aulas extra
-- activities			 -> Se o aluno tem atividades extra-curriculares
-- schoolsup			 -> Se o aluno recorreu a suporte educacional adicional
-- reason				 -> Razoes à qual o aluno escolheu a escola que frequenta
-- pstatus				 ->	Tipo de relacionamento dos pais
-- TokenPassword		 -> Token que o estudante tem de devolver para recuperar a password
-- TokenPasswordDateTime -> Data e hora de quando o estudante pediu para recuperar a password
-- Student_Number		 -> Numero do estudante
create table stb.Students(
	studentID int primary key identity(1,1) not null,
	studentName nvarchar(60) not null,
	sex char not null,
	birthDate date not null,
	email nvarchar(60) not null,
	studentPassword nvarchar(128) not null,
	schoolID int not null,
	foreign key(schoolID) references stb.school(schoolID)
	on delete cascade on update cascade,
	guardianID int not null,
	famsize varchar(3) not null, 
	health smallint not null ,
	walc smallint not null,
	dalc smallint not null, 
	goout smallint not null,
	freetime smallint not null, 
	famrel smallint not null, 
	romantic bit not null, 
	internet bit not null,
	higher bit not null, 
	absences smallint not null, 
	failures smallint not null, 
	studytime smallint not null, 
	traveltime smallint not null, 
	nursery bit not null, 
	paid bit not null, 
	activities bit not null,
	schoolsup bit not null,
	reason nvarchar(50) not null, 
	pstatus nvarchar(50) not null,
	TokenPassword uniqueidentifier,
	TokenPasswordDateTime datetime,
	Student_Number int not null,
	foreign key (guardianID) references stb.Guardian(guardianID)
	on delete cascade on update cascade,
) on fgStudent

-- studentID -> ID do estudante
-- addressID -> ID da morada
-- Principal -> Se a morada é a pricipal ou nao (apenas pode ter uma pricipal)
create table stb.Address_Students(
	address_studendID int primary key identity(1,1) not null,
	studentID int not null,
	foreign key(studentID) references stb.Students(studentID)
	on delete cascade on update cascade,
	addressID int not null,
	foreign key(addressID) references stb.Address(addressID)
	on delete cascade on update cascade,
	Principal bit
) on fgStudent

CREATE UNIQUE NONCLUSTERED INDEX IX_Address_Students ON stb.Address_Students
	(
	studentID,
	Principal
	) WITH( IGNORE_DUP_KEY = OFF) ON fgStudent

-- GuardianID -> ID do encarregado de educaçao
-- addressID  -> ID da morada
-- Principal  -> Se a morada é a pricipal ou nao (apenas pode ter uma pricipal)
create table stb.Address_Guardian(
	address_guardianID int primary key identity(1,1) not null,
	GuardianID int not null,
	foreign key(guardianID) references stb.Guardian(guardianID)
	on delete cascade on update cascade,
	addressID int not null,
	foreign key(addressID) references stb.Address(addressID)
	on delete cascade on update cascade,
	Principal bit
) on fgGuardian

CREATE UNIQUE NONCLUSTERED INDEX IX_Address_Guardians ON stb.Address_Guardian
	(
	GuardianID,
	Principal
	) WITH(  IGNORE_DUP_KEY = OFF) ON fgGuardian




-- jobID	   -> ID do Tipo de trabalho
-- languagesID -> ID da lingua para traduzir
-- description -> Traduçao
create table stb.Job_Translation(
	job_translation int primary key identity(1,1) not null,
	jobID int not null,
	foreign key(jobID) references stb.Job(jobID)
	on delete cascade on update cascade,
	languagesID int not null,
	foreign key(languagesID) references stb.Languages(languagesID),
	description nvarchar(100) not null
) on fgGuardian

-- educationID -> ID do Tipo de educaçao
-- languagesID -> ID da lingua para traduzir
-- description -> Traduçao
create table stb.Education_Translation(
	education_translation int primary key identity(1,1) not null,
	educationID int not null,
	foreign key(educationID) references stb.Education(educationID)
	on delete cascade on update cascade,
	languagesID int not null,
	foreign key(languagesID) references stb.Languages(languagesID),
	description nvarchar(100) not null
) on fgGuardian


-- scientific_areaID -> ID da area cientifica
-- languagesID		 -> ID da lingua para traduzir
-- description		 -> Traduçao
create table stb.Scientific_Area_Translation(
	scientific_area_translationID int primary key identity(1,1) not null,
	scientific_areaID int not null,
	foreign key(scientific_areaID) references stb.Scientific_Area(scientific_areaID)
	on delete cascade on update cascade,
	languagesID int not null,
	foreign key(languagesID) references stb.Languages(languagesID),
	description nvarchar(100) not null
) on fgOther

-- SchoolYear -> Ano escolar
-- Closed	  -> Se o ano está a decorrer
create table stb.SchoolYear (
SchoolYear int primary key not null,
Closed bit 
)  on fgOther

-- SchoolYear -> Ano escolar da inscriçao
-- StudentID  -> ID do estudante que esta a ser inscrito
-- SubjectId  -> ID da disciplina onde o aluno esta a ser inscrito
create table stb.Closed_Subscriptions(
	closed_subscriptionID int primary key identity(1,1) not null,
	SchoolYear int not null foreign key(SchoolYear) references stb.SchoolYear(SchoolYear),
	StudentID int not null  foreign key(StudentID) references stb.Students(StudentID),
	SubjectId int not null  foreign key(SubjectId) references stb.Subjects(SubjectId)
) on fgSubscriptionGrades

-- closed_subscriptionID -> ID da inscriçao
-- P1					 -> Nota dp 1º Periodo
-- P2					 -> Nota dp 2º Periodo
-- P3					 -> Nota dp 3º Periodo
create table stb.Closed_Grades(
	closed_gradesID int primary key identity(1,1) not null,
	closed_subscriptionID int foreign key(closed_subscriptionID) references stb.Closed_Subscriptions(closed_subscriptionID),
	P1 float,
	P2 float,
	P3 float
) on fgSubscriptionGrades

-- guardianID	 -> ID do encarregado de educaçao que este email está a ser enviado
-- studentID	 -> ID do estudante que este email está a ser enviado
-- DatetimeEmail -> Data e hora de quando este email esta a ser enviado
-- SubjectEmail	 -> Tópico do email
-- BodyEmail	 -> Corpo do email
create table stb.Emails(
	EmailID int primary key identity(1,1) not null,
	guardianID int foreign key(guardianID) references stb.Guardian(guardianID),
	studentID int foreign key(studentID) references stb.Students(studentID),
	DatetimeEmail datetime,
	SubjectEmail nvarchar(300),
	BodyEmail nvarchar(300)
)on fgOther
 
-- SQLServerUser	-> Utilizador SQL
-- ErrorDescription -> Descriçao do erro SQL
-- DatetimeError	-> Data e hora em que o erro foi feito
create table stb.Errors(
	ErrorID int primary key identity(1,1) not null,
	SQLServerUser nvarchar(200),
	ErrorDescription nvarchar(400),
	DatetimeError datetime,
)on fgOther