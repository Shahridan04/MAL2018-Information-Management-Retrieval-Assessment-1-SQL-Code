sql
-- Create schema for CW1
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'CW1')
BEGIN
    EXEC('CREATE SCHEMA CW1');
END
GO
-- Create USER table
CREATE TABLE CW1.[User] (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Email VARCHAR(100) NOT NULL UNIQUE,
    UserName VARCHAR(100) NOT NULL,
    Role VARCHAR(20) NOT NULL CHECK (Role IN ('Admin', 'User')),
    CreateDate DATETIME NOT NULL DEFAULT GETDATE()
);
GO
-- Create TRAIL table
CREATE TABLE CW1.Trail (
    TrailID INT IDENTITY(1,1) PRIMARY KEY,
    TrailName VARCHAR(100) NOT NULL,
    Length DECIMAL(5,2) NOT NULL CHECK (Length > 0),
    ElevationGain INT CHECK (ElevationGain >= 0),
    RouteType VARCHAR(50) NOT NULL CHECK (RouteType IN ('Loop', 'Out & Back', 'Point to Point')),
    Difficulty VARCHAR(20) NOT NULL CHECK (Difficulty IN ('Easy', 'Moderate', 'Hard')),
    Duration INT CHECK (Duration > 0),
    Description TEXT,
    OwnerID INT NOT NULL,
    CreateDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (OwnerID) REFERENCES CW1.[User](UserID)
);
GO
-- Create LOCATION_POINT table
CREATE TABLE CW1.LocationPoint (
    PointID INT IDENTITY(1,1) PRIMARY KEY,
    TrailID INT NOT NULL,
    SequenceNumber INT NOT NULL CHECK (SequenceNumber > 0),
    Latitude DECIMAL(10,8) NOT NULL CHECK (Latitude BETWEEN -90 AND 90),
    Longitude DECIMAL(11,8) NOT NULL CHECK (Longitude BETWEEN -180 AND 180),
    Elevation INT,
    CreateDate DATETIME NOT NULL DEFAULT GETDATE(),
    FOREIGN KEY (TrailID) REFERENCES CW1.Trail(TrailID) ON DELETE CASCADE,
    UNIQUE (TrailID, SequenceNumber)
);
GO
-- Create FEATURE table
CREATE TABLE CW1.Feature (
    FeatureID INT IDENTITY(1,1) PRIMARY KEY,
    FeatureName VARCHAR(50) NOT NULL UNIQUE,
    FeatureDescription VARCHAR(200),
    CreateDate DATETIME NOT NULL DEFAULT GETDATE()
);
GO
-- Create ACTIVITY table
CREATE TABLE CW1.Activity (
    ActivityID INT IDENTITY(1,1) PRIMARY KEY,
    ActivityName VARCHAR(50) NOT NULL UNIQUE,
    ActivityDescription VARCHAR(200),
    CreateDate DATETIME NOT NULL DEFAULT GETDATE()
);
GO
-- Create TRAIL_FEATURE link table
CREATE TABLE CW1.TrailFeature (
    TrailID INT NOT NULL,
    FeatureID INT NOT NULL,
    CreateDate DATETIME NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (TrailID, FeatureID),
    FOREIGN KEY (TrailID) REFERENCES CW1.Trail(TrailID) ON DELETE CASCADE,
    FOREIGN KEY (FeatureID) REFERENCES CW1.Feature(FeatureID) ON DELETE CASCADE
);
GO
-- Create TRAIL_ACTIVITY link table
CREATE TABLE CW1.TrailActivity (
    TrailID INT NOT NULL,
    ActivityID INT NOT NULL,
    CreateDate DATETIME NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (TrailID, ActivityID),
    FOREIGN KEY (TrailID) REFERENCES CW1.Trail(TrailID) ON DELETE CASCADE,
    FOREIGN KEY (ActivityID) REFERENCES CW1.Activity(ActivityID) ON DELETE CASCADE
);
GO
-- Create TRAIL_LOG table
CREATE TABLE CW1.TrailLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    TrailID INT NOT NULL,
    TrailName VARCHAR(100),
    OwnerID INT,
    OwnerName VARCHAR(100),
    ActionType VARCHAR(20) NOT NULL CHECK (ActionType IN ('INSERT', 'UPDATE', 'DELETE')),
    ActionDate DATETIME NOT NULL DEFAULT GETDATE()
);
GO
-- Insert sample users (including required accounts)
INSERT INTO CW1.[User] (Email, UserName, Role) VALUES
('grace@plymouth.ac.uk', 'Grace Hopper', 'Admin'),
('tim@plymouth.ac.uk', 'Tim Berners-Lee', 'Admin'),
('ada@plymouth.ac.uk', 'Ada Lovelace', 'User');
GO
-- Insert sample trails
INSERT INTO CW1.Trail (TrailName, Length, ElevationGain, RouteType, Difficulty, Duration, Description, OwnerID) 
VALUES
('Plymbridge Circular', 5.00, 147, 'Loop', 'Easy', 120, 
 'A gentle circular walk through ancient oak woodlands, beside the beautiful River Plym. Within the woods are remains of the area''s industrial past and there are breathtaking views across the valley from the viaduct.', 
 1),
('Plymouth Waterfront Walk', 8.50, 50, 'Out & Back', 'Easy', 150, 
 'A scenic coastal walk along Plymouth''s historic waterfront, offering stunning views of the Sound and naval heritage.', 
 2),
('Dartmoor Ridge Trail', 12.30, 450, 'Point to Point', 'Hard', 300, 
 'A challenging trail across Dartmoor''s rugged terrain with spectacular panoramic views.', 
 1);
GO
-- Insert location points for Plymbridge Circular (Trail 1)
INSERT INTO CW1.LocationPoint (TrailID, SequenceNumber, Latitude, Longitude, Elevation) VALUES
(1, 1, 50.40890000, -4.10250000, 50),
(1, 2, 50.40950000, -4.10350000, 55),
(1, 3, 50.41000000, -4.10450000, 60),
(1, 4, 50.40950000, -4.10550000, 58),
(1, 5, 50.40890000, -4.10350000, 52);

-- Insert location points for Plymouth Waterfront Walk (Trail 2)
INSERT INTO CW1.LocationPoint (TrailID, SequenceNumber, Latitude, Longitude, Elevation) VALUES
(2, 1, 50.37550000, -4.14270000, 5),
(2, 2, 50.37600000, -4.14300000, 5),
(2, 3, 50.37650000, -4.14350000, 8),
(2, 4, 50.37700000, -4.14400000, 10);

-- Insert location points for Dartmoor Ridge Trail (Trail 3)
INSERT INTO CW1.LocationPoint (TrailID, SequenceNumber, Latitude, Longitude, Elevation) VALUES
(3, 1, 50.57500000, -3.95000000, 200),
(3, 2, 50.58000000, -3.94500000, 350),
(3, 3, 50.58500000, -3.94000000, 450);
GO
-- Insert sample features
INSERT INTO CW1.Feature (FeatureName, FeatureDescription) VALUES
('Dog-friendly', 'Suitable for walking with dogs'),
('Kid-friendly', 'Suitable for children and families'),
('Scenic', 'Beautiful views and landscapes'),
('Partially paved', 'Some sections have paved pathways'),
('Wildlife', 'Opportunities to see local wildlife'),
('Historic sites', 'Contains historical points of interest');
GO
-- Insert sample activities
INSERT INTO CW1.Activity (ActivityName, ActivityDescription) VALUES
('Hiking', 'Walking on trails and paths'),
('Running', 'Trail running activity'),
('Walking', 'Casual walking'),
('Birding', 'Bird watching opportunities'),
('Bike touring', 'Cycling along the trail');
GO
-- Link trails to features
INSERT INTO CW1.TrailFeature (TrailID, FeatureID) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),  -- Plymbridge: 5 features
(2, 2), (2, 3), (2, 4),                    -- Waterfront: 3 features
(3, 3), (3, 5);                            -- Dartmoor: 2 features
GO
-- Link trails to activities
INSERT INTO CW1.TrailActivity (TrailID, ActivityID) VALUES
(1, 1), (1, 3), (1, 4),                    -- Plymbridge: 3 activities
(2, 1), (2, 2), (2, 3), (2, 5),            -- Waterfront: 4 activities
(3, 1), (3, 2);                            -- Dartmoor: 2 activities
GO
-- Verify User table
SELECT * FROM CW1.[User];

-- Verify Trail table
SELECT * FROM CW1.Trail;

-- Verify LocationPoint table
SELECT * FROM CW1.LocationPoint;

-- Verify Feature table
SELECT * FROM CW1.Feature;

-- Verify Activity table
SELECT * FROM CW1.Activity;

-- Verify TrailFeature table
SELECT * FROM CW1.TrailFeature;

-- Verify TrailActivity table
SELECT * FROM CW1.TrailActivity;

-- Verify TrailLog table (empty until trigger is implemented)
SELECT * FROM CW1.TrailLog;
