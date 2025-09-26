use STB_DB
go
ALTER TABLE stb.Students ADD studentPasswordHashed varbinary(50) NULL
go
update  stb.Students set studentPasswordHashed=HashBytes('MD5',studentPassword)
go
alter table stb.Students  drop column studentPassword
go
ALTER TABLE stb.Students ADD studentPassword varbinary(50) NULL
go
update  stb.Students set studentPassword=studentPasswordHashed
go
alter table stb.Students  drop column studentPasswordHashed
go
--select * from stb.Students where studentPassword=HashBytes('MD5',convert(nvarchar(128),'Password1'))
--------------------------------------------------

create master key encryption by password = 'password123';
go
create certificate certificate1
with subject = 'protect data';
go
create symmetric key symmetrickey1 
 with algorithm = aes_128 
 encryption by certificate certificate1;
go
alter table stb.students 
add email_encrypt varbinary(max) null
go
open symmetric key symmetrickey1
decryption by certificate certificate1;
go
update stb.students 
set email_encrypt = encryptbykey (key_guid('symmetrickey1'),convert(varchar(MAX),EMAIL))
from stb.students 
go
alter table stb.Students  drop column EMAIL
go
ALTER TABLE stb.Students ADD EMAIL varbinary(MAX) NULL
GO
update stb.students 
set email = email_encrypt
from stb.students 
GO

select email, convert(varchar, decryptbykey(email)) as 'decrypted EMAIL' from stb.students 
go

--close symmetric key symmetrickey1;
go