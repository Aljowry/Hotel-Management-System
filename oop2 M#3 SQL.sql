create DATABASE javaHotel2;
USE javaHotel2;

CREATE TABLE Guest (
    guestID INT PRIMARY KEY AUTO_INCREMENT,
    Fname VARCHAR(50) NOT NULL,
    Lname VARCHAR(50) NOT NULL,
    Gender VARCHAR(1) NOT NULL,
    Email VARCHAR(20),
    Phone VARCHAR(15),
    Pass VARCHAR(20) NOT NULL,
    Username VARCHAR(20) NOT NULL UNIQUE,
    customerPoints DECIMAL(10,2) DEFAULT 0,
    CONSTRAINT chk_gender CHECK (Gender IN ('M', 'F'))
);

INSERT INTO Guest (Fname, Lname, Gender, Email, Phone, Pass, Username) VALUES 
('Lina', 'Bashammakh', 'F', 'lina@gmail.com', '0551234567', 'lina12', 'linabash'),
('Omar', 'Alqahtani', 'M', 'omarq@gmail.com', '0509876543', 'omar111', 'omarq'),
('Sara', 'Alshehri', 'F', 'sara.s@gmail.com', '0541122334', 's123', 'sarash'),
('Fahad', 'Alotaibi', 'M', 'fahad.o@gmail.com', '0532233445', 'fahad111', 'fahado'),
('Maya', 'Alharbi', 'F', 'maya_h@gmail.com', '0523344556', 'mayaya', 'mayah'),
('Abdullah', 'Alzahrani', 'M', 'abdullah.z@gmail.com', '0567788990', 'abd123', 'abdulz'),
('Noura', 'Almutairi', 'F', 'noura@gmail.com', '0578899001', 'nor111', 'nouram'),
('Yousef', 'Alshammari', 'M', 'ysh@gmail.com', '0589988776', 'y111', 'yousefs'),
('Hadeel', 'Alanzi', 'F', 'hadeel.an@gmail.com', '0591122334', 'h111', 'hadeela'),
('Rakan', 'Aldossari', 'M', 'rakan.d@gmail.com', '0512233445', 'rakan123', 'rakand');

CREATE TABLE Employee (
    EmployeeID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) NOT NULL UNIQUE,
    FName VARCHAR(50) NOT NULL,
    LName VARCHAR(50) NOT NULL,
    Gender VARCHAR(1) CHECK(Gender IN ('M', 'F')) NOT NULL,
    Phone_number VARCHAR(20) ,
    DateOfBirth DATE NOT NULL,
    Email VARCHAR(100),
    Pass VARCHAR(100) NOT NULL,
    isManager boolean default false,
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary > 0)
);



INSERT INTO Employee (Username, FName, LName, Gender, Phone_number, DateOfBirth, Email, Pass, Salary) VALUES 
('employee1', 'Adel', 'Mahmoud', 'M','0501234567', '1987-01-15', 'adel@gmail.com', 'emp111', 8500.00),
('employee2', 'Rawan', 'Bakr','F', '0569988776', '1993-05-03', 'rawan@gmail.com', 'emp222', 7200.00);


CREATE TABLE Administrator (
    AdminID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Pass VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone_number VARCHAR(20),
    FName VARCHAR(50) NOT NULL,
    LName VARCHAR(50) NOT NULL,
    Gender VARCHAR(1) NOT NULL CHECK (Gender IN ('M', 'F')),
    Salary DECIMAL(10,2) NOT NULL CHECK (Salary > 0)
);

INSERT INTO Administrator (Username, Pass, Email, Phone_number, FName, LName, Gender, Salary) 
VALUES ('admin1', '123', 'sara@aurorahotels.com', '0541110001', 'Sara', 'Alshammari', 'F', 12000);

CREATE TABLE Admin_Employee_Management (
    AdminID INT NOT NULL,
    EmployeeID INT NOT NULL,
    PRIMARY KEY (AdminID, EmployeeID),
    FOREIGN KEY (AdminID) REFERENCES Administrator(AdminID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Guest_Employee_Service (
    GuestID INT NOT NULL,
    EmployeeID INT NOT NULL,
    PRIMARY KEY (GuestID, EmployeeID),
    FOREIGN KEY (GuestID) REFERENCES Guest(GuestID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Room (
    RoomID INT PRIMARY KEY AUTO_INCREMENT,
    Room_type VARCHAR(50) CHECK(Room_type IN ('Single', 'Suite', 'Presidential')),
    isAvailable BOOLEAN DEFAULT TRUE,
    Price_per_night DECIMAL(10,2),
    adultCapacity INT,
    childCapacity INT
);

CREATE TABLE Service (
    ServiceID INT PRIMARY KEY AUTO_INCREMENT,
    Service_name VARCHAR(100),
    Price DECIMAL(10,2)
);

INSERT INTO Service (Service_name, Price) VALUES
('Room Cleaning', 80.00),
('Spa Treatment', 120.00);

CREATE TABLE Room_Service (
    RoomID INT NOT NULL,
    ServiceID INT NOT NULL,
    PRIMARY KEY (RoomID, ServiceID),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (ServiceID) REFERENCES Service(ServiceID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE Reservation (
    ReservationID INT PRIMARY KEY AUTO_INCREMENT,
    RoomID INT NOT NULL,
    Check_in_date DATE NOT NULL,
    Check_out_date DATE NOT NULL,
    isVIP boolean default false,
    Reservation_status ENUM('Reserved', 'Checked-in', 'Checked-out', 'Cancelled') DEFAULT 'Reserved',
    GuestID INT NOT NULL,
    FOREIGN KEY (GuestID) REFERENCES Guest(GuestID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID) ON DELETE CASCADE ON UPDATE CASCADE,
    CHECK(Check_out_date > Check_in_date)
);


DELIMITER //

CREATE TRIGGER AddPointsAfterReservation
AFTER INSERT ON Reservation
FOR EACH ROW
BEGIN
    UPDATE Guest
    SET customerPoints = customerPoints + 10
    WHERE GuestID = NEW.GuestID;
END;
//

DELIMITER ;

-- Dummy Reservations
INSERT INTO Room (Room_type, isAvailable, Price_per_night, adultCapacity, childCapacity) VALUES
('Single', TRUE, 400.00, 1, 0),
('Suite', TRUE, 1000.00, 2, 2),
('Presidential', TRUE, 3500.00, 4, 4);

INSERT INTO Reservation (RoomID, GuestID, Check_in_date, Check_out_date) VALUES
(1, 1, '2025-05-01', '2025-05-05'),
(2, 2, '2025-05-02', '2025-05-06'),
(3, 3, '2025-05-10', '2025-05-12');

CREATE TABLE Payment (
    ReservationID INT NOT NULL,
    dateOFPayemnt DATE,
    Amount DECIMAL(10,2),
    isConfirmed BOOLEAN,
    payment_num INT NOT NULL AUTO_INCREMENT,
    discount DECIMAL(10,2),
    afterDiscount DECIMAL(10,2),
    customerPoints DECIMAL(10,2),
    PRIMARY KEY (payment_num, ReservationID),
    FOREIGN KEY (ReservationID) REFERENCES Reservation(ReservationID) ON DELETE CASCADE ON UPDATE CASCADE
);

ALTER TABLE Payment
ADD CONSTRAINT chk_positive_amount CHECK (Amount > 0);

CREATE TABLE Review (
    ReviewID INT PRIMARY KEY AUTO_INCREMENT,
    Username VARCHAR(50),
    reviewText TEXT,
    Rating INT CHECK (Rating BETWEEN 1 AND 5),
    GuestID INT NOT NULL,
    FOREIGN KEY (GuestID) REFERENCES Guest(GuestID) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE VIEW ConfirmedPayments AS
SELECT * FROM Payment
WHERE isConfirmed = TRUE;

CREATE VIEW ReservationDetails AS
SELECT 
    R.ReservationID,
    G.Username AS GuestUsername,
    G.Fname AS GuestFirstName,
    G.Lname AS GuestLastName,
    R.Check_in_date,
    R.Check_out_date
FROM Reservation R
JOIN Guest G ON R.GuestID = G.GuestID
JOIN Room RM ON R.RoomID = RM.RoomID;

DELIMITER //

CREATE FUNCTION IsWeekend() RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE todayDay INT;
    SET todayDay = DAYOFWEEK(CURDATE());
    RETURN todayDay = 6 OR todayDay = 7;
END;
//

CREATE FUNCTION IsEligible(customerPoints DECIMAL(10,2)) RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    RETURN customerPoints >= 3.0;
END;
//

CREATE FUNCTION CalculateDiscount(amount DECIMAL(10,2), customerPoints DECIMAL(10,2)) RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF IsWeekend() OR IsEligible(customerPoints) THEN
        RETURN amount * 0.10;
    ELSE
        RETURN 0;
    END IF;
END;
//

DELIMITER ;
