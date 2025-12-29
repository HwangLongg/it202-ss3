-- tắt chế độ an toàn để có thể xóa và cập nhật dữ liệu thoải mái
set sql_safe_updates = 0;

-- chuẩn bị: tạo cơ sở dữ liệu
drop database if exists quan_ly_dao_tao;
create database quan_ly_dao_tao;
use quan_ly_dao_tao;

-- bài 2: tạo bảng student và thêm dữ liệu
create table student (
    student_id int primary key auto_increment,
    full_name varchar(100) not null,
    date_of_birth date,
    email varchar(100) unique
);

insert into student (full_name, date_of_birth, email) values
('nguyen van anh', '2003-01-01', 'anh.nguyen@gmail.com'),
('tran thi binh', '2003-05-12', 'binh.tran@gmail.com'),
('le van cuong', '2002-11-20', 'cuong.le@gmail.com');

-- xem danh sách sinh viên ban đầu
select * from student;

-- bài 3: cập nhật và xóa sinh viên
-- thêm sinh viên lỗi để test lệnh xóa
insert into student (full_name, email) values ('sinh vien loi', 'loi@gmail.com');

-- cập nhật thông tin
update student set email = 'cuong.new@gmail.com' where student_id = 3;
update student set date_of_birth = '2003-06-15' where student_id = 2;

-- xóa sinh viên lỗi bằng tên (chạy được nhờ lệnh set ở đầu file)
delete from student where full_name = 'sinh vien loi';

-- xem lại danh sách sau khi sửa và xóa
select * from student;

-- bài 4: quản lý môn học (subject)
create table subject (
    subject_id int primary key auto_increment,
    subject_name varchar(100) not null,
    credit int check (credit > 0)
);

insert into subject (subject_name, credit) values
('toan cao cap', 3),
('lap trinh c', 4),
('co so du lieu', 3);

-- cập nhật môn học
update subject set credit = 4 where subject_id = 1;
update subject set subject_name = 'lap trinh python' where subject_id = 2;

select * from subject;

-- bài 5: quản lý đăng ký môn học (enrollment)
create table enrollment (
    student_id int,
    subject_id int,
    enroll_date date,
    primary key (student_id, subject_id),
    foreign key (student_id) references student(student_id),
    foreign key (subject_id) references subject(subject_id)
);

insert into enrollment (student_id, subject_id, enroll_date) values
(1, 1, '2023-09-01'),
(1, 3, '2023-09-01'),
(2, 1, '2023-09-02');

-- xem tất cả lượt đăng ký
select * from enrollment;
-- xem đăng ký của sinh viên anh (id=1)
select * from enrollment where student_id = 1;

-- bài 6: quản lý điểm sinh viên (score)
create table score (
    student_id int,
    subject_id int,
    mid_score float check (mid_score >= 0 and mid_score <= 10),
    final_score float check (final_score >= 0 and final_score <= 10),
    primary key (student_id, subject_id),
    foreign key (student_id) references student(student_id),
    foreign key (subject_id) references subject(subject_id)
);

insert into score (student_id, subject_id, mid_score, final_score) values
(1, 1, 8.0, 8.5),
(2, 1, 7.0, 6.5),
(1, 3, 9.0, 9.5);

-- cập nhật điểm cho sinh viên bình (id=2)
update score set final_score = 7.5 where student_id = 2 and subject_id = 1;

-- xem bảng điểm và lọc sinh viên giỏi
select * from score;
select * from score where final_score >= 8;

-- bài 7: tổng quản lý dữ liệu đào tạo
-- thêm sinh viên mới
insert into student (full_name, date_of_birth, email) 
values ('pham van dung', '2003-03-03', 'dung.pham@gmail.com');

-- tự động lấy id của sinh viên 'pham van dung' vừa thêm để đăng ký môn
insert into enrollment (student_id, subject_id, enroll_date) 
select student_id, 1, '2023-10-01' from student where full_name = 'pham van dung';

insert into enrollment (student_id, subject_id, enroll_date) 
select student_id, 2, '2023-10-01' from student where full_name = 'pham van dung';

-- thêm điểm cho sinh viên dũng
insert into score (student_id, subject_id, mid_score, final_score)
select student_id, 1, 6.0, 7.0 from student where full_name = 'pham van dung';

-- xóa một lượt đăng ký không hợp lệ (môn 2 của dũng)
delete from enrollment 
where student_id = (select student_id from student where full_name = 'pham van dung') 
and subject_id = 2;

-- lấy danh sách tổng hợp cuối cùng
select 
    s.full_name as 'tên sinh viên', 
    sub.subject_name as 'tên môn học', 
    sc.mid_score as 'điểm giữa kỳ', 
    sc.final_score as 'điểm cuối kỳ'
from student s
join score sc on s.student_id = sc.student_id
join subject sub on sc.subject_id = sub.subject_id;