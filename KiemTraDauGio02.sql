create database qlsinhvien;
use qlsinhvien;

-- 1. Bảng Department
create table department (
    deptid char(5) primary key,
    deptname varchar(50) not null
);
-- 2. Bảng Student
create table student (
    studentid char(6) primary key,
    fullname varchar(50),
    gender varchar(10),
    birthdate date,
    deptid char(5),
    foreign key (deptid) references department(deptid)
);
-- 3. Bảng Course
create table course (
    courseid char(6) primary key,
    coursename varchar(50),
    credits int
);
-- 4. Bảng Enrollment
create table enrollment (
    studentid char(6),
    courseid char(6),
    score float,
    primary key (studentid, courseid),
    foreign key (studentid) references student(studentid),
    foreign key (courseid) references course(courseid)
);
-- thêm dữ liệu mẫu 
insert into department values
('it','information technology'),
('ba','business administration'),
('acc','accounting');

insert into student values
('s00001','nguyen an','male','2003-05-10','it'),
('s00002','tran binh','male','2003-06-15','it'),
('s00003','le hoa','female','2003-08-20','ba'),
('s00004','pham minh','male','2002-12-12','acc'),
('s00005','vo lan','female','2003-03-01','it'),
('s00006','do hung','male','2002-11-11','ba'),
('s00007','nguyen mai','female','2003-07-07','acc'),
('s00008','tran phuc','male','2003-09-09','it');

insert into course values
('c00001','database systems',3),
('c00002','c programming',3),
('c00003','microeconomics',2),
('c00004','financial accounting',3);

insert into enrollment values
('s00001','c00001',8.5),
('s00001','c00002',7.0),
('s00002','c00001',6.5),
('s00003','c00003',7.5),
('s00004','c00004',8.0),
('s00005','c00001',9.0),
('s00006','c00003',6.0),
('s00007','c00004',7.0),
('s00008','c00001',5.5),
('s00008','c00002',6.5);
-- PHẦN A 
-- Câu 1: tạo view student_basic cơ bản 
create view view_studentbasic as
select s.studentid, s.fullname, d.deptname
from student s join department d on s.deptid = d.deptid;

select * from view_studentbasic;
-- Câu 2: Tạo Index cho cột FullName
create index idx_student_fullname on student(fullname);
-- Câu 3:
delimiter $$
create procedure getstudentsit()
begin
    select s.studentid, s.fullname, s.gender, s.birthdate, d.deptname
    from student s join department d on s.deptid = d.deptid
    where d.deptname = 'information technology';
end $$
delimiter ;

call getstudentsit();

-- Câu 4a: View đếm số sinh viên mỗi khoa
create view view_studentcountbydept as
select d.deptname, count(s.studentid) as totalstudents
from department d left join student s on d.deptid = s.deptid
group by d.deptname;
-- Câu 4b:khoa co nhiều sính viên nhất 
select *
from view_studentcountbydept
where totalstudents = (select max(totalstudents) from view_studentcountbydept);
-- Câu 5: Stored Procedure GetTopScoreStudent
delimiter $$
create procedure gettopscorestudent(in p_courseid char(6))
begin
    select s.studentid, s.fullname, c.coursename, e.score
    from enrollment e
    join student s on e.studentid = s.studentid
    join course c on e.courseid = c.courseid
    where e.courseid = p_courseid
      and e.score = (select max(score) from enrollment where courseid = p_courseid);
end $$
delimiter ;

call gettopscorestudent('c00001');
-- Bài 6a: Tạo View View_IT_Enrollment_DB
create view view_it_enrollment_db as
select e.studentid, e.courseid, e.score
from enrollment e
join student s on e.studentid = s.studentid
join department d on s.deptid = d.deptid
where d.deptname = 'information technology'
  and e.courseid = 'c00001'
with check option;