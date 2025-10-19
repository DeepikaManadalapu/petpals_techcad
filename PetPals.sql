CREATE DATABASE PetPalsDB2;
USE PetPalsDB2;

-- Shelter Table
CREATE TABLE ShelterInfo (
    ShelterID INT PRIMARY KEY AUTO_INCREMENT,
    ShelterName VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL
);

-- Pet Table
CREATE TABLE PetDetails (
    PetID INT PRIMARY KEY AUTO_INCREMENT,
    PetName VARCHAR(50) NOT NULL,
    PetAge INT CHECK (PetAge >= 0),
    PetBreed VARCHAR(50),
    PetType VARCHAR(20) CHECK (PetType IN ('Dog','Cat','Bird','Other')),
    IsAvailable BIT DEFAULT 1,
    ShelterID INT,
    FOREIGN KEY (ShelterID) REFERENCES ShelterInfo(ShelterID)
);

-- Donation Table
CREATE TABLE DonationRecords (
    DonationID INT PRIMARY KEY AUTO_INCREMENT,
    DonorName VARCHAR(100) NOT NULL,
    DonationType VARCHAR(20) CHECK (DonationType IN ('Cash','Item')),
    DonationAmount DECIMAL(10,2),
    DonationItem VARCHAR(100),
    DonationDate DATE NOT NULL,
    ShelterID INT,
    FOREIGN KEY (ShelterID) REFERENCES ShelterInfo(ShelterID)
);

-- Adoption Event Table
CREATE TABLE EventList (
    EventID INT PRIMARY KEY AUTO_INCREMENT,
    EventTitle VARCHAR(100) NOT NULL,
    EventDate DATE NOT NULL,
    Venue VARCHAR(100) NOT NULL
);

-- Participant Table
CREATE TABLE EventParticipants (
    ParticipantID INT PRIMARY KEY AUTO_INCREMENT,
    FullName VARCHAR(100) NOT NULL,
    RoleType VARCHAR(20) CHECK (RoleType IN ('Shelter','Adopter')),
    EventID INT,
    FOREIGN KEY (EventID) REFERENCES EventList(EventID)
);

-- Adoption Table
CREATE TABLE AdoptionHistory (
    AdoptionID INT PRIMARY KEY AUTO_INCREMENT,
    PetID INT,
    AdopterName VARCHAR(100),
    AdoptionDate DATE,
    FOREIGN KEY (PetID) REFERENCES PetDetails(PetID)
);


-- 3. Insert Sample Data


-- Shelters
INSERT INTO ShelterInfo (ShelterName, City) VALUES
('Guardian Angels Shelter', 'Chennai'),
('Safe Nest Shelter', 'Bangalore'),
('Care4Animals', 'Hyderabad'),
('LovePaws NGO', 'Delhi'),
('Helping Hands Shelter', 'Mumbai');

-- Pets
INSERT INTO PetDetails (PetName, PetAge, PetBreed, PetType, IsAvailable, ShelterID) VALUES
('Rocky', 2, 'Labrador', 'Dog', 1, 1),
('Milo', 1, 'Persian', 'Cat', 1, 1),
('Buddy', 3, 'Beagle', 'Dog', 1, 2),
('Luna', 4, 'Siamese', 'Cat', 0, 2),
('Bruno', 5, 'German Shepherd', 'Dog', 1, 3),
('Rio', 1, 'Parrot', 'Bird', 1, 3),
('Daisy', 6, 'Pug', 'Dog', 0, 4),
('Simba', 2, 'Golden Retriever', 'Dog', 1, 4),
('Snowball', 3, 'Husky', 'Dog', 1, 5),
('Chloe', 2, 'Bulldog', 'Dog', 1, 5);

-- Donations
INSERT INTO DonationRecords (DonorName, DonationType, DonationAmount, DonationItem, DonationDate, ShelterID) VALUES
('Rahul Mehta', 'Cash', 6000, NULL, '2023-01-15', 1),
('Ananya Rao', 'Item', NULL, 'Dog Food', '2023-02-10', 2),
('David Lee', 'Cash', 3000, NULL, '2023-02-12', 1),
('Sahana N', 'Item', NULL, 'Cat Toys', '2023-03-05', 3),
('Sunil Kumar', 'Cash', 12000, NULL, '2023-04-01', 4),
('Meera', 'Cash', 3500, NULL, '2023-04-15', 5),
('Kiran', 'Item', NULL, 'Blankets', '2023-05-20', 2),
('Pooja', 'Cash', 2700, NULL, '2023-06-18', 3),
('Ajay', 'Cash', 4500, NULL, '2023-07-10', 4),
('Nisha', 'Item', NULL, 'Pet Medicines', '2023-08-01', 1);

-- Events
INSERT INTO EventList (EventTitle, EventDate, Venue) VALUES
('Adoption Fest', '2023-06-10', 'Chennai'),
('Paws Carnival', '2023-07-15', 'Bangalore'),
('Rescue Fair', '2023-08-20', 'Hyderabad'),
('Adopt4Life', '2023-09-25', 'Delhi'),
('Animal Love Camp', '2023-10-05', 'Mumbai');

-- Participants
INSERT INTO EventParticipants (FullName, RoleType, EventID) VALUES
('Guardian Angels Shelter', 'Shelter', 1),
('Safe Nest Shelter', 'Shelter', 2),
('Care4Animals', 'Shelter', 3),
('LovePaws NGO', 'Shelter', 4),
('Helping Hands Shelter', 'Shelter', 5),
('Rahul Mehta', 'Adopter', 1),
('Ananya Rao', 'Adopter', 2),
('David Lee', 'Adopter', 3),
('Pooja', 'Adopter', 4),
('Nisha', 'Adopter', 5);

-- Adoptions
INSERT INTO AdoptionHistory (PetID, AdopterName, AdoptionDate) VALUES
(4, 'Rahul Mehta', '2023-06-11'),
(7, 'Ananya Rao', '2023-07-16');

-- 4. Queries (Basic → Advanced)


-- Example Basic Query
SELECT PetName, PetAge, PetBreed, PetType FROM PetDetails WHERE IsAvailable = 1;

-- Example Intermediate Query
SELECT DISTINCT PetBreed FROM PetDetails WHERE (PetAge BETWEEN 1 AND 3) OR PetAge > 5;

-- Example Advanced Query
SELECT s.ShelterName, COUNT(a.AdoptionID) AS TotalAdoptions
FROM ShelterInfo s
JOIN PetDetails p ON s.ShelterID = p.ShelterID
JOIN AdoptionHistory a ON p.PetID = a.PetID
GROUP BY s.ShelterName
ORDER BY TotalAdoptions DESC LIMIT 1;

-- Stored Procedure
DELIMITER //
CREATE PROCEDURE UpdateShelterInfo(IN sid INT, IN newName VARCHAR(100), IN newCity VARCHAR(100))
BEGIN
    UPDATE ShelterInfo
    SET ShelterName = newName, City = newCity
    WHERE ShelterID = sid;
END //
DELIMITER ;

-- View
CREATE VIEW DonationSummary AS
SELECT YEAR(DonationDate) AS Year, MONTH(DonationDate) AS Month, SUM(DonationAmount) AS Total
FROM DonationRecords
GROUP BY YEAR(DonationDate), MONTH(DonationDate);

-- Trigger
DELIMITER //
CREATE TRIGGER MarkUnavailable
AFTER INSERT ON AdoptionHistory
FOR EACH ROW
BEGIN
    UPDATE PetDetails SET IsAvailable = 0 WHERE PetID = NEW.PetID;
END //
DELIMITER ;
