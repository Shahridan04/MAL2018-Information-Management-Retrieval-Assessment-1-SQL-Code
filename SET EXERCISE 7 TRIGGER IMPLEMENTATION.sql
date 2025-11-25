sql
-- Create trigger to automatically log new trail additions
CREATE TRIGGER CW1.trg_LogNewTrail
ON CW1.Trail
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Insert log entry for each newly inserted trail
    INSERT INTO CW1.TrailLog (TrailID, TrailName, OwnerID, OwnerName, ActionType)
    SELECT 
        i.TrailID,
        i.TrailName,
        i.OwnerID,
        u.UserName,
        'INSERT'
    FROM inserted i
    INNER JOIN CW1.[User] u ON i.OwnerID = u.UserID;
END;
GO

SELECT * FROM CW1.TrailLog;

INSERT INTO CW1.Trail (TrailName, Length, ElevationGain, RouteType, Difficulty, Duration, Description, OwnerID)
VALUES 
('Trigger Test Trail', 4.50, 80, 'Loop', 'Easy', 75, 
 'A test trail to demonstrate the automatic logging trigger functionality.', 1);

-- Check TrailLog table after trail insertion
SELECT * FROM CW1.TrailLog;

-- Verify the trail exists in the Trail table
SELECT TrailID, TrailName, OwnerID, CreateDate 
FROM CW1.Trail 
WHERE TrailName = 'Trigger Test Trail';

-- Test trigger with multiple insertions in one statement
INSERT INTO CW1.Trail (TrailName, Length, ElevationGain, RouteType, Difficulty, Duration, Description, OwnerID)
VALUES 
('Batch Test Trail 1', 3.00, 50, 'Loop', 'Easy', 60, 'First batch test trail', 2),
('Batch Test Trail 2', 5.50, 120, 'Out & Back', 'Moderate', 100, 'Second batch test trail', 3);

-- Check TrailLog table after batch insertion
SELECT * FROM CW1.TrailLog
ORDER BY LogID;

-- Test that trigger works with stored procedure
EXEC CW1.sp_CreateTrail
    @TrailName = 'Stored Procedure Test Trail',
    @Length = 7.80,
    @ElevationGain = 200,
    @RouteType = 'Point to Point',
    @Difficulty = 'Hard',
    @Duration = 150,
    @Description = 'Trail created via stored procedure to test trigger integration.',
    @OwnerID = 1;

-- Check TrailLog after stored procedure insertion
SELECT * FROM CW1.TrailLog
ORDER BY LogID DESC;
