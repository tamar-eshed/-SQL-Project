create database greg_cafe
                  
create table Waiters 
(
W_Id nvarchar(9) primary key  not null,
W_name nvarchar (20) not null,
W_Salary int  not null,
W_NumOfHourInFact int not null,
W_NumOfHourInMonth int not null,
W_NumOfPoint int not null
)
insert into Waiters values
('037753542','NoaOzan','43','20','20','17'),('217353035','SiraCon','45','23','20','13'),
('324107878','TamarChen','50','28','20','22'),('327753547','BotLevu','40','23','20','3'),
('022178450','AvigailLov','40','40','20','14'),('307753141','DavidPertz','41','29','20','20'),
('329845761','IsraelKelman','40','21','20','16'),('210125844','DanielNoy','48','36','20','10')
select * from Waiters

create table Clients 
(
Cl_Code int primary key identity(1,1) not null,
Cl_Name nvarchar (30) not null,
Cl_NumOfTelephone nvarchar(11)  not null,
Cl_Clud int check (Cl_Clud=0 or Cl_Clud=1)
)
insert into Clients values
('TelShalom','0507652541','1'),('YelBenShalom','0503255121','1'),
('OdayaSela','0528745623','0'),('NavaDyan','0548845652','0'),
('DanCoresh','0558456500','1'),('AyalLav','0512544544','0'),
('MayanDan','0576381021','0'),('TamiKolp','0522257458','1')
select * from Clients

create table Courses
(
C_Code int primary key identity(1,1) not null,
C_NameOfCourse nvarchar (30) not null,
C_Price int not null,
)
  insert into Courses values
('Greek morning','350'),('American Waffles','164'),
('Breakfast for two','400'),('Lasagna','210'),
('Turkish Burekas','73'),('Falafel Shakshuka','150'),
('Lentil quinoa salad','68'),('American toast','59')
select * from Courses

create table Orders  
(
O_Code int primary key identity(1,1) not null,
O_Cl_Code int foreign key references Clients(Cl_Code) not null,
O_W_Code nvarchar(9) foreign key references Waiters(W_Id) ,
O_Date datetime not null,
O_Bolean nvarchar(10) check(O_Bolean=('to sit') or O_Bolean=('to take'))not null,
O_NumOfPerson int not null,
O_SumOfOrders int not null,
O_SumOfTip int not null,
O_Status int check (O_Status=0 or O_Status=1) not null
)
insert into Orders values
('3','037753542','05/08/23 09:36','to sit','5','127','20','0'),
('2','329845761','06/28/24 16:25','to take','7','250','25','0'),
('8','022178450','03/03/24 22:01','to sit','2','160','2','0'),
('1','324107878','12/24/23 11:30','to sit','13','800','50','1'),
('7','327753547','06/12/24 12:50','to take','10','652','10','0'),
('4','307753141','07/08/24 17:12','to sit','8','431','16','0'),
('6','324107878','11/09/23 21:32','to take','20','1060','100','0'),
('5','037753542','07/01/24 13:05','to take','4','110','15','1')
select * from Orders

create table CoursesInOrder
(
CO_Code int primary key identity(1,1) not null,
CO_O_Code int foreign key references Orders(O_Code) not null,
CO_C_Code  int foreign key references Courses(C_Code) not null,
CO_Amount int not null,
)
insert into CoursesInOrder values
('3','5','10'),('2','4','3'),
('8','6','2'),('6','1','8'),
('4','8','4'),('1','2','6'),
('5','7','20'),('7','3','17')
select * from CoursesInOrder

create table Tablles
(
T_Code int primary key identity(1,1) not null,
T_Status int check (T_Status=0 or T_Status=1) not null
) 
insert into Tablles values
('1'),('1'),
('0'),('0'),
('0'),('1'),
('1'),('0')
select * from Tablles

create table TabllesInOrder
(
TO_Code int primary key identity(1,1) not null,
TO_O_Code int foreign key references Orders(O_Code) not null,
TO_T_Code int foreign key references Tablles(T_Code) not null,
)
insert into TabllesInOrder values 
('8','5'),('2','2'),
('7','1'),('8','3'),
('2','7'),('4','3'),
('3','6'),('1','8')
select * from TabllesInOrder


-----------שאילתות----------------
--1
select W_name 
from Waiters 
where W_NumOfHourInFact> 30 
--2
select W_Id,COUNT(*) as count
from Waiters ,Orders 
where Waiters.W_Id=Orders.O_W_Code 
group by W_Id 
having COUNT(*)=2
--3
select O_Code
from Orders
where  DATEPART(hh,O_Date) < 13.5
--4
select Cl_Name 
from  Orders inner join Clients 
on Clients.Cl_Code=O_Cl_Code 
where Cl_Clud=1 and O_SumOfTip>30

-----------שאילתות מורכבות----------------
--5
(select top 1 CO_C_Code,O_Date,sum(CO_Amount) 
as UnPopolary 
from CoursesInOrder inner join Orders 
on CO_O_Code=O_Code  
group by CO_C_Code,O_Date
having dateAdd(MONTH, -1, getDate()) <= Orders.O_Date) 
order by sum(CO_Amount)


--6
(select top 1 W_Id ,W_name ,O_Date ,sum(O_SumOfTip) 
as MaxTip
from Orders inner join Waiters 
on O_W_Code=W_Id  
group by W_Id ,W_name,O_Date 
having dateAdd(day, -14, getDate()) <= Orders.O_Date ) 
order by sum(O_SumOfTip) desc

-----------טבלאות מדומות-------------
--7
go
create view Salary
as
select W_Id,W_name,W_Salary,W_NumOfHourInFact,W_NumOfHourInMonth,W_NumOfHourInFact*W_Salary+W_NumOfPoint*(W_Salary*0.2) 
as Monthly_Salary
,sum(O_SumOfTip) as Tip
from Orders inner join Waiters 
on Orders.O_W_Code=W_Id 
where  datepart(mm,getdate()) = datepart(mm,O_Date) and   datepart(yy,getdate()) = datepart(yy,O_Date)
group by W_Id,W_name,W_Salary,W_NumOfHourInFact,W_NumOfHourInMonth,W_NumOfHourInFact*W_Salary+W_NumOfPoint*(W_Salary*0.2) 
select * from [dbo].[Salary]

--8 
go
create view Tablle
as
select TO_T_Code,W_name,Cl_Name,TO_O_Code
from TabllesInOrder inner join Orders 
on TO_O_Code=O_Code inner join Clients 
on O_Cl_Code=Cl_Code inner join Waiters 
on W_Id=O_W_Code
where O_Date='03/03/24 22:01'
select * from [dbo].[Tablle]

-----------------טריגר -------------------------
--9. . טריגר של עדכון המלצר בהזמנה שנכנסה למאגר  
--הכנסת מלצר שכתוב בהזמה שכבר הסתיימה או שלא שובץ עדיין לאף הזמנה להזמנה שנכנסה עכשיו

go
create trigger UpdateOrder
on [dbo].[Orders]
for insert 
as 
begin
declare @W nvarchar(9),@C int ,@id nvarchar
select @C=O_Code from inserted
select @W=(select W_Id from Waiters where W_Id not in 
(select W_Id from Waiters inner join Orders on W_Id=O_W_Code where O_Status=0))
update Orders
set O_W_Code=@W
where O_Code=@C
end

insert into Orders
values
('5',null,'04/01/24 10:36','to sit','5','127','20','0'),
('3',null,'05/08/23 09:36','to sit','5','127','20','0')
select * from Orders
select [dbo].[fun10]() 

update Orders
set O_Status=1 
where O_Code=1





-----------פונקציה-------------
--10 
go
alter function fun10()
returns nvarchar(9)
as begin
declare @id nvarchar (9)
set @id=(select top 1( W_Id )from (select  W_Id,count(O_Code) as MinOfOrders from Waiters inner join Orders on W_Id=O_W_Code  
where dateAdd(day,-14, getDate()) < O_Date and  O_Status=1   group by W_Id) as sd order by sd.MinOfOrders )
return @id
end
select [dbo].[fun10] ()

--11 פונקציה שמקבלת פרטי הזמנה ומוסיפה הזמנה ושולחנות בהזמנה במידה ופנוי
go
alter procedure fun11 @O_Cl_Code int,@O_Date datetime,@O_Bolean nvarchar,@O_NumOfPerson int
as begin
if(@O_Bolean='to take')
    begin
    insert into Orders
    values(@O_Cl_Code,null,@O_Date,@O_Bolean,@O_NumOfPerson,0,0,0) 
    end
if(@O_Bolean='to sit')
begin
    if((select count(T_Code)from Tablles where T_Status=1)>=(@O_NumOfPerson%2+@O_NumOfPerson/2))
     begin
        insert into Orders
        values(@O_Cl_Code,null,@O_Date,@O_Bolean,@O_NumOfPerson,0,0,0) 
        declare @j int= (select max(O_Code) from Orders)
        declare @i int =(select max(T_Code)from Tablles)
        declare @c int=1
        while (@i >=1 and @c<=(@O_NumOfPerson%2+@O_NumOfPerson/2))
            begin
            if((select T_Status from Tablles where T_Code=@i)=1)
                begin
                insert into TabllesInOrder
                values (@j,@i)
                update Tablles 
                set T_Status=0 where T_Code=@i
                set @c=@c+1
                end
                set @i=@i-1
            end   
     end
     else
      begin
      print 'not Order'
      end
end
end

exec fun11 
2,'06/28/24 16:25','to take',7
3,'037753542','07/18/23 09:36','to take',2
select O_Date from Orders where O_Code=7
select *from Orders
--12
go
alter function fun12(@O_NumOfPerson int)
returns table
as 
return (select top (@O_NumOfPerson%2+@O_NumOfPerson/2) T_Code from Tablles where T_Status= 1)

select * from [dbo].[fun12](5) 








create procedure ccc
as begin
declare @last_code int= (select max(O_Code) from orders)
declare @s int,@i int,@table int
while(@last_code>=1)
begin
select @s=O_Status from Orders where O_Code=@last_code
if (@s=1)
    begin
    declare @t1 table (t1_code int primary key identity (1,1),t_table int)
    insert into @t1(t_table) select TO_T_Code from TabllesInOrder where TO_O_Code=@last_code
    SELECT * FROM @t1
    select @i=max(t1_code) from @t1
    while(@i>=1)
        begin
        select @table=t_table from @t1 where t1_code=@i
        update Tablles
         set T_Status=1
         where T_Code=@table
         set @i=@i-1
end
end
set @last_code=@last_code-1
end
end
exec ccc
select * from Tablles inner join TabllesInOrder on T_Code=TO_T_Code
select * from Orders
select * from TabllesInOrder
UPDATE Tablles 
set T_Status=1
where T_Code=8

UPDATE Orders 
set O_Status=1
where O_Code=11






-------------טריגר-------------
----9. .טריגר של עדכון הזמנה בודק אם ההזמנה עודכנה לסטטוס סגורה 
----בודק האם יש שולחן הזמנה שמחכה למלצר ומשייכת את המלצר להזמנה הממתינה

--go
--alter trigger UpdateOrders
--on [dbo].[Orders]
--for insert 
--as 
--begin
--declare @S int,@C int ,@id nvarchar
--select @S=O_Status from inserted
--select @id=O_W_Code from inserted
--if(@S=1)
--    begin
--    select @C=O_Code from Orders where O_W_Code=null
--    if(@C != null)
--       begin
--       update Orders
--       set O_W_Code =@id
--       where O_Code=@C
--       update Orders
--       set O_Status= 0 where O_Code=@C
--       delete from TabllesInOrder where TO_O_Code=@S
--       end
--    end
--end

--insert into Orders
--values
--('5',null,'04/01/24 10:36','to sit','5','127','20','1'),
--('3',null,'05/08/23 09:36','to sit','5','127','20','0')
--select * from Orders

--update Orders
--set O_Status=1 
--where O_Code=10



--קבלי 2 תאריכים ותציגי מה יהיו 3 ההזמנות הכי יקרות
select top 3 O_Code,O_Date,O_SumOfOrders 
as MaxSum 
from Orders  
group by O_SumOfOrders,O_Code,O_Date
having  O_Date >'04/01/24 22:01' and O_Date <'08/01/24 17:12' 
order by O_SumOfOrders desc


