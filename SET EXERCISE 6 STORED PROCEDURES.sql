sql
-- Create stored procedure to insert a new trail
CREATE PROCEDURE CW1.sp_CreateTrail
    @TrailName VARCHAR(100),
    @Length DECIMAL(5,2),
    @ElevationGain INT,
    @RouteType VARCHAR(50),
    @Difficulty VARCHAR(20),
    @Duration INT,
    @Description VARCHAR(MAX),
    @OwnerID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate that owner exists
        IF NOT EXISTS (SELECT 1 FROM CW1.[User] WHERE UserID = @OwnerID)
        BEGIN
            RAISERROR('Invalid OwnerID. User does not exist.', 16, 1);
            RETURN;
        END
        
        -- Insert the new trail
        INSERT INTO CW1.Trail (TrailName, Length, ElevationGain, RouteType, 
                               Difficulty, Duration, Description, OwnerID)
        VALUES (@TrailName, @Length, @ElevationGain, @RouteType, 
                @Difficulty, @Duration, @Description, @OwnerID);
        
        -- Return the new TrailID
        SELECT SCOPE_IDENTITY() AS NewTrailID;
        
    END TRY
    BEGIN CATCH
        -- Error handling
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Create stored procedure to retrieve a specific trail
CREATE PROCEDURE CW1.sp_GetTrailByID
    @TrailID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        TrailID,
        TrailName,
        Length,
        ElevationGain,
        RouteType,
        Difficulty,
        Duration,
        CAST(Description AS VARCHAR(MAX)) AS Description,
        OwnerID,
        CreateDate
    FROM CW1.Trail
    WHERE TrailID = @TrailID;
    
    -- Return row count to indicate if trail was found
    IF @@ROWCOUNT = 0
    BEGIN
        RAISERROR('Trail not found with TrailID: %d', 16, 1, @TrailID);
    END
END;
GO

-- Create stored procedure to retrieve all trails
CREATE PROCEDURE CW1.sp_GetAllTrails
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        TrailID,
        TrailName,
        Length,
        ElevationGain,
        RouteType,
        Difficulty,
        Duration,
        CAST(Description AS VARCHAR(MAX)) AS Description,
        OwnerID,
        CreateDate
    FROM CW1.Trail
    ORDER BY TrailName;
END;
GO

-- Create stored procedure to update an existing trail
CREATE PROCEDURE CW1.sp_UpdateTrail
    @TrailID INT,
    @TrailName VARCHAR(100),
    @Length DECIMAL(5,2),
    @ElevationGain INT,
    @RouteType VARCHAR(50),
    @Difficulty VARCHAR(20),
    @Duration INT,
    @Description VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Check if trail exists
        IF NOT EXISTS (SELECT 1 FROM CW1.Trail WHERE TrailID = @TrailID)
        BEGIN
            RAISERROR('Trail not found with TrailID: %d', 16, 1, @TrailID);
            RETURN;
        END
        
        -- Update the trail
        UPDATE CW1.Trail
        SET TrailName = @TrailName,
            Length = @Length,
            ElevationGain = @ElevationGain,
            RouteType = @RouteType,
            Difficulty = @Difficulty,
            Duration = @Duration,
            Description = @Description
        WHERE TrailID = @TrailID;
        
        -- Return number of rows affected
        SELECT @@ROWCOUNT AS RowsAffected;
        
    END TRY
    BEGIN CATCH
        -- Error handling
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Create stored procedure to delete a trail
CREATE PROCEDURE CW1.sp_DeleteTrail
    @TrailID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Check if trail exists
        IF NOT EXISTS (SELECT 1 FROM CW1.Trail WHERE TrailID = @TrailID)
        BEGIN
            RAISERROR('Trail not found with TrailID: %d', 16, 1, @TrailID);
            RETURN;
        END
        
        -- Delete the trail (CASCADE will handle related records)
        DELETE FROM CW1.Trail
        WHERE TrailID = @TrailID;
        
        -- Return number of rows affected
        SELECT @@ROWCOUNT AS RowsAffected;
        
    END TRY
    BEGIN CATCH
        -- Error handling
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- View trails BEFORE insertion
SELECT * FROM CW1.Trail ORDER BY TrailID;

-- Execute CREATE procedure
EXEC CW1.sp_CreateTrail 
    @TrailName = 'Test Valley Walk',
    @Length = 6.50,
    @ElevationGain = 120,
    @RouteType = 'Out & Back',
    @Difficulty = 'Moderate',
    @Duration = 110,
    @Description = 'A moderate walk through Test Valley with gentle climbs and scenic views.',
    @OwnerID = 3;

-- View trails AFTER insertion
SELECT * FROM CW1.Trail ORDER BY TrailID;

-- Execute READ procedure for a specific trail
EXEC CW1.sp_GetTrailByID @TrailID = 1;

-- Execute READ procedure for all trails
EXEC CW1.sp_GetAllTrails;

-- View specific trail BEFORE update
SELECT * FROM CW1.Trail WHERE TrailID = 4;

-- Execute UPDATE procedure
EXEC CW1.sp_UpdateTrail
    @TrailID = 4,
    @TrailName = 'Test Valley Walk',
    @Length = 7.20,
    @ElevationGain = 150,
    @RouteType = 'Out & Back',
    @Difficulty = 'Hard',
    @Duration = 130,
    @Description = 'A challenging walk through Test Valley with steep climbs and spectacular panoramic views.';

-- View specific trail AFTER update
SELECT * FROM CW1.Trail WHERE TrailID = 4;

-- View all trails BEFORE deletion
SELECT TrailID, TrailName FROM CW1.Trail ORDER BY TrailID;

-- Execute DELETE procedure
EXEC CW1.sp_DeleteTrail @TrailID = 4;

-- View all trails AFTER deletion
SELECT TrailID, TrailName FROM CW1.Trail ORDER BY TrailID;

-- Test error handling - invalid OwnerID
EXEC CW1.sp_CreateTrail 
    @TrailName = 'Invalid Owner Trail',
    @Length = 5.00,
    @ElevationGain = 100,
    @RouteType = 'Loop',
    @Difficulty = 'Easy',
    @Duration = 90,
    @Description = 'This should fail due to invalid owner.',
    @OwnerID = 999;

-- Test error handling - non-existent trail
EXEC CW1.sp_DeleteTrail @TrailID = 999;
