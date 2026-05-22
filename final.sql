CREATE DATABASE finalexam;
USE finalexam;


CREATE TABLE Customers(
    Customer_ID VARCHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(50) NOT NULL,
    Phone_Number VARCHAR(15) UNIQUE NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Join_Date DATE NOT NULL
);


CREATE TABLE Insurance_Packages(
    Package_ID VARCHAR(10) PRIMARY KEY,
    Package_Name VARCHAR(100) NOT NULL,
    Max_Limit DECIMAL(18,2) CHECK(Max_Limit > 0) NOT NULL,
    Base_Premium DECIMAL(18,2) NOT NULL
);


CREATE TABLE Policies(
    Policy_ID VARCHAR(10) PRIMARY KEY,
    Customer_ID VARCHAR(5),
    Package_ID VARCHAR(10),
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Status_Po ENUM('Active', 'Expired', 'Cancelled'),

    FOREIGN KEY (Customer_ID)
    REFERENCES Customers(Customer_ID),

    FOREIGN KEY (Package_ID)
    REFERENCES Insurance_Packages(Package_ID)
);


CREATE TABLE Claims(
    Claim_ID VARCHAR(10) PRIMARY KEY,
    Policy_ID VARCHAR(10),
    Claim_Date DATE NOT NULL,
    Claim_Amount DECIMAL(18,2) NOT NULL,
    Status_Ca ENUM('Pending', 'Approved', 'Rejected'),

    FOREIGN KEY (Policy_ID)
    REFERENCES Policies(Policy_ID)
);


CREATE TABLE Claim_Processing_Log(
    Log_ID VARCHAR(5) PRIMARY KEY,
    Claim_ID VARCHAR(10) NOT NULL,
    Action_Detail VARCHAR(100) NOT NULL,
    Recorded_At DATETIME NOT NULL,
    Processor VARCHAR(20) NOT NULL,

    FOREIGN KEY (Claim_ID)
    REFERENCES Claims(Claim_ID)
);

INSERT INTO Customers VALUES
('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-05-01');


INSERT INTO Insurance_Packages VALUES
('PKG01', 'Bao hiem Suc khoe Gold', 500000000, 5000000),
('PKG02', 'Bao hiem O to Liberty', 1000000000, 15000000),
('PKG03', 'Bao hiem Nhan tho An Binh', 2000000000, 25000000),
('PKG04', 'Bao hiem Du lich Quoc te', 100000000, 1000000),
('PKG05', 'Bao hiem Tai nan 24/7', 200000000, 2500000);


INSERT INTO Policies VALUES
('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');


INSERT INTO Claims VALUES
('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');


INSERT INTO Claim_Processing_Log VALUES
('L001', 'CLM901', 'Da nhan ho so hien truong', '2024-06-15 09:00:00', 'Admin_01'),
('L002', 'CLM901', 'Chap nhan boi thuong xe tai nan', '2024-06-20 14:30:00', 'Admin_01'),
('L003', 'CLM902', 'Dang tham dinh ho so benh an', '2025-10-22 10:00:00', 'Admin_02'),
('L004', 'CLM904', 'Tu choi do loi co y cua khach hang', '2026-01-16 16:00:00', 'Admin_03'),
('L005', 'CLM905', 'Da thanh toan qua chuyen khoan', '2025-02-15 08:30:00', 'Accountant_01');


UPDATE Insurance_Packages
SET Max_Limit = Max_Limit * 1.5
WHERE Max_Limit > 500000000;

DELETE FROM Claim_Processing_Log
WHERE Recorded_At < '2025-06-17';

SELECT Policy_ID,
       Customer_ID,
       Package_ID,
       Start_Date,
       End_Date,
       Status_Po
FROM Policies
WHERE Status_Po = 'Active'
AND YEAR(End_Date) = 2026;


SELECT c.Full_Name,
       ip.Package_Name,
       p.Start_Date,
       cl.Claim_Amount
FROM Customers c

JOIN Policies p
ON c.Customer_ID = p.Customer_ID

JOIN Insurance_Packages ip
ON p.Package_ID = ip.Package_ID

LEFT JOIN Claims cl
ON p.Policy_ID = cl.Policy_ID;


SELECT c.Full_Name,
       SUM(cl.Claim_Amount) AS Total_Approved
FROM Customers c

JOIN Policies p
ON c.Customer_ID = p.Customer_ID

JOIN Claims cl
ON p.Policy_ID = cl.Policy_ID

WHERE cl.Status_Ca = 'Approved'

GROUP BY c.Full_Name

HAVING SUM(cl.Claim_Amount) > 50000000;


SELECT ip.Package_Name,
       COUNT(*) AS Total_Register
FROM Insurance_Packages ip

JOIN Policies p
ON ip.Package_ID = p.Package_ID

GROUP BY ip.Package_Name

ORDER BY Total_Register DESC

LIMIT 1;

CREATE INDEX idx_policies_status_start
ON Policies(Status_Po, Start_Date);

CREATE VIEW view_active_policies AS
SELECT p.Policy_ID,
       c.Full_Name,
       ip.Package_Name,
       p.Start_Date,
       p.End_Date
FROM Policies p

JOIN Customers c
ON p.Customer_ID = c.Customer_ID

JOIN Insurance_Packages ip
ON p.Package_ID = ip.Package_ID

WHERE p.Status_Po = 'Active';


SELECT * FROM view_active_policies;