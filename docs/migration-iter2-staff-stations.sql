-- Migration Iter2: bảng phân công trạm/bãi xe cho Staff (UC58 - BR-67).
-- Chạy một lần trên database đã tạo từ car_rental_db.sql bản cũ. Chạy lại cũng không lỗi.
-- Staff chưa được phân trạm vẫn được xem tất cả các bãi như trước.
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'StaffStationAssignments')
BEGIN
    CREATE TABLE [dbo].[StaffStationAssignments](
        [AssignmentId] [int] IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [StaffUserId] [int] NOT NULL,
        [StationName] [nvarchar](100) NOT NULL,
        [AssignedByManagerId] [int] NULL,
        [AssignedAt] [datetime2](7) NOT NULL DEFAULT (sysdatetime()),
        CONSTRAINT [UQ_StaffStationAssignments] UNIQUE ([StaffUserId], [StationName]),
        CONSTRAINT [FK_StaffStationAssignments_Staff] FOREIGN KEY([StaffUserId]) REFERENCES [dbo].[Users] ([UserId]),
        CONSTRAINT [FK_StaffStationAssignments_Manager] FOREIGN KEY([AssignedByManagerId]) REFERENCES [dbo].[Users] ([UserId])
    );
END
GO
