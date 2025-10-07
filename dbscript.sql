USE [master]
GO
/****** Object:  Database [ApiGateway]    Script Date: 2025-10-05 7:11:37 PM ******/
CREATE DATABASE [ApiGateway]

ALTER DATABASE [ApiGateway] SET COMPATIBILITY_LEVEL = 150
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [ApiGateway].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [ApiGateway] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [ApiGateway] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [ApiGateway] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [ApiGateway] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [ApiGateway] SET ARITHABORT OFF 
GO
ALTER DATABASE [ApiGateway] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [ApiGateway] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [ApiGateway] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [ApiGateway] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [ApiGateway] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [ApiGateway] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [ApiGateway] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [ApiGateway] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [ApiGateway] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [ApiGateway] SET  DISABLE_BROKER 
GO
ALTER DATABASE [ApiGateway] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [ApiGateway] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [ApiGateway] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [ApiGateway] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [ApiGateway] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [ApiGateway] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [ApiGateway] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [ApiGateway] SET RECOVERY FULL 
GO
ALTER DATABASE [ApiGateway] SET  MULTI_USER 
GO
ALTER DATABASE [ApiGateway] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [ApiGateway] SET DB_CHAINING OFF 
GO
ALTER DATABASE [ApiGateway] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [ApiGateway] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [ApiGateway] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [ApiGateway] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
EXEC sys.sp_db_vardecimal_storage_format N'ApiGateway', N'ON'
GO
ALTER DATABASE [ApiGateway] SET QUERY_STORE = OFF
GO
USE [ApiGateway]
GO
/****** Object:  Table [dbo].[ApiUsage]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[ApiUsage](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[CustomerId] [int] NOT NULL,
	[AppUserId] [int] NULL,
	[Endpoint] [nvarchar](200) NOT NULL,
	[OccurredAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AppUser]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AppUser](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ExternalId] [nvarchar](100) NOT NULL,
	[CustomerId] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Customer]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Customer](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[ApiKey] [uniqueidentifier] NOT NULL,
	[TierId] [int] NOT NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[MonthlyInvoice]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[MonthlyInvoice](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[CustomerId] [int] NOT NULL,
	[Year] [int] NOT NULL,
	[Month] [int] NOT NULL,
	[TotalRequests] [int] NOT NULL,
	[UnitPrice] [money] NOT NULL,
	[FixedTierPrice] [money] NOT NULL,
	[TotalAmount] [money] NOT NULL,
	[GeneratedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[RateLimitWindow]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[RateLimitWindow](
	[Id] [bigint] IDENTITY(1,1) NOT NULL,
	[CustomerId] [int] NOT NULL,
	[WindowStartUtc] [datetime2](7) NOT NULL,
	[CountInWindow] [int] NOT NULL,
	[Month] [int] NOT NULL,
	[Year] [int] NOT NULL,
	[MonthlyCount] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Tier]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Tier](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](50) NOT NULL,
	[MonthlyQuota] [int] NOT NULL,
	[RpsLimit] [int] NOT NULL,
	[MonthlyPrice] [money] NOT NULL,
	[IsActive] [bit] NOT NULL,
	[UpdatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[ApiUsage] ON 
GO
INSERT [dbo].[ApiUsage] ([Id], [CustomerId], [AppUserId], [Endpoint], [OccurredAt]) VALUES (139, 96, NULL, N'/api/summary', CAST(N'2025-10-05T13:41:33.7517380' AS DateTime2))
GO
INSERT [dbo].[ApiUsage] ([Id], [CustomerId], [AppUserId], [Endpoint], [OccurredAt]) VALUES (140, 96, NULL, N'/api/summary', CAST(N'2025-10-05T13:41:33.7684022' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[ApiUsage] OFF
GO
SET IDENTITY_INSERT [dbo].[Customer] ON 
GO
INSERT [dbo].[Customer] ([Id], [Name], [ApiKey], [TierId], [IsActive], [CreatedAt]) VALUES (96, N'Acme', N'11111111-1111-1111-1111-111111111111', 172, 1, CAST(N'2025-10-05T13:41:33.7347622' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[Customer] OFF
GO
SET IDENTITY_INSERT [dbo].[MonthlyInvoice] ON 
GO
INSERT [dbo].[MonthlyInvoice] ([Id], [CustomerId], [Year], [Month], [TotalRequests], [UnitPrice], [FixedTierPrice], [TotalAmount], [GeneratedAt]) VALUES (98, 96, 2025, 10, 2, 0.0000, 0.0000, 0.0000, CAST(N'2025-10-05T13:41:33.9138165' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[MonthlyInvoice] OFF
GO
SET IDENTITY_INSERT [dbo].[RateLimitWindow] ON 
GO
INSERT [dbo].[RateLimitWindow] ([Id], [CustomerId], [WindowStartUtc], [CountInWindow], [Month], [Year], [MonthlyCount]) VALUES (81, 96, CAST(N'2025-10-05T13:41:33.0000000' AS DateTime2), 3, 10, 2025, 3)
GO
SET IDENTITY_INSERT [dbo].[RateLimitWindow] OFF
GO
SET IDENTITY_INSERT [dbo].[Tier] ON 
GO
INSERT [dbo].[Tier] ([Id], [Name], [MonthlyQuota], [RpsLimit], [MonthlyPrice], [IsActive], [UpdatedAt]) VALUES (172, N'Free', 100, 2, 0.0000, 1, CAST(N'2025-10-05T13:41:33.6764963' AS DateTime2))
GO
INSERT [dbo].[Tier] ([Id], [Name], [MonthlyQuota], [RpsLimit], [MonthlyPrice], [IsActive], [UpdatedAt]) VALUES (173, N'Pro', 100000, 10, 50.0000, 1, CAST(N'2025-10-05T13:41:33.6764963' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[Tier] OFF
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__AppUser__2EBD9717CA3837EC]    Script Date: 2025-10-05 7:11:37 PM ******/
ALTER TABLE [dbo].[AppUser] ADD UNIQUE NONCLUSTERED 
(
	[ExternalId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Monthly]    Script Date: 2025-10-05 7:11:37 PM ******/
ALTER TABLE [dbo].[MonthlyInvoice] ADD  CONSTRAINT [UQ_Monthly] UNIQUE NONCLUSTERED 
(
	[CustomerId] ASC,
	[Year] ASC,
	[Month] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [UQ_Window]    Script Date: 2025-10-05 7:11:37 PM ******/
ALTER TABLE [dbo].[RateLimitWindow] ADD  CONSTRAINT [UQ_Window] UNIQUE NONCLUSTERED 
(
	[CustomerId] ASC,
	[WindowStartUtc] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UX_Tier_Name]    Script Date: 2025-10-05 7:11:37 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [UX_Tier_Name] ON [dbo].[Tier]
(
	[Name] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Customer] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Customer] ADD  DEFAULT (sysutcdatetime()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[MonthlyInvoice] ADD  DEFAULT (sysutcdatetime()) FOR [GeneratedAt]
GO
ALTER TABLE [dbo].[Tier] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Tier] ADD  DEFAULT (sysutcdatetime()) FOR [UpdatedAt]
GO
ALTER TABLE [dbo].[ApiUsage]  WITH CHECK ADD FOREIGN KEY([AppUserId])
REFERENCES [dbo].[AppUser] ([Id])
GO
ALTER TABLE [dbo].[ApiUsage]  WITH CHECK ADD FOREIGN KEY([CustomerId])
REFERENCES [dbo].[Customer] ([Id])
GO
ALTER TABLE [dbo].[AppUser]  WITH CHECK ADD FOREIGN KEY([CustomerId])
REFERENCES [dbo].[Customer] ([Id])
GO
ALTER TABLE [dbo].[Customer]  WITH CHECK ADD FOREIGN KEY([TierId])
REFERENCES [dbo].[Tier] ([Id])
GO
ALTER TABLE [dbo].[MonthlyInvoice]  WITH CHECK ADD FOREIGN KEY([CustomerId])
REFERENCES [dbo].[Customer] ([Id])
GO
ALTER TABLE [dbo].[RateLimitWindow]  WITH CHECK ADD FOREIGN KEY([CustomerId])
REFERENCES [dbo].[Customer] ([Id])
GO
/****** Object:  StoredProcedure [dbo].[sp_GenerateMonthlyInvoices]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[sp_GenerateMonthlyInvoices]
  @NowUtc DATETIME2
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @Year INT = DATEPART(YEAR, @NowUtc);
  DECLARE @Month INT = DATEPART(MONTH, @NowUtc);

  ;WITH usage_month AS (
    SELECT c.Id AS CustomerId,
           @Year AS [Year], @Month AS [Month],
           COUNT(*) AS TotalRequests,
           MAX(t.MonthlyPrice) AS FixedTierPrice
    FROM dbo.Customer c
    JOIN dbo.Tier t ON t.Id = c.TierId
    LEFT JOIN dbo.ApiUsage u
      ON u.CustomerId = c.Id
     AND DATEPART(YEAR, u.OccurredAt) = @Year
     AND DATEPART(MONTH, u.OccurredAt) = @Month
    WHERE c.IsActive = 1
    GROUP BY c.Id
  )
  MERGE dbo.MonthlyInvoice AS tgt
  USING (
    SELECT CustomerId, [Year], [Month], TotalRequests, FixedTierPrice
    FROM usage_month
  ) AS src
  ON tgt.CustomerId=src.CustomerId AND tgt.[Year]=src.[Year] AND tgt.[Month]=src.[Month]
  WHEN MATCHED THEN UPDATE SET
    tgt.TotalRequests = src.TotalRequests,
    tgt.FixedTierPrice = src.FixedTierPrice,
    tgt.UnitPrice = 0, -- flat pricing per tier in this challenge
    tgt.TotalAmount = src.FixedTierPrice,
    tgt.GeneratedAt = SYSUTCDATETIME()
  WHEN NOT MATCHED THEN INSERT (CustomerId,[Year],[Month],TotalRequests,UnitPrice,FixedTierPrice,TotalAmount)
    VALUES (src.CustomerId, src.[Year], src.[Month], src.TotalRequests, 0, src.FixedTierPrice, src.FixedTierPrice);
END
GO
/****** Object:  StoredProcedure [dbo].[sp_TryConsume]    Script Date: 2025-10-05 7:11:37 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   PROCEDURE [dbo].[sp_TryConsume]
    @CustomerId     INT,
    @NowUtc         DATETIME2,
    @MaxRps         INT,
    @MonthlyQuota   INT,
    @Allowed        BIT OUTPUT,
    @Reason         NVARCHAR(64) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- Floor to whole seconds (no overflow)
    DECLARE @ws datetime2(0) = DATETIME2FROMPARTS(
        YEAR(@NowUtc), MONTH(@NowUtc), DAY(@NowUtc),
        DATEPART(HOUR,   @NowUtc),
        DATEPART(MINUTE, @NowUtc),
        DATEPART(SECOND, @NowUtc),
        0, 0
    );
    DECLARE @month INT = DATEPART(MONTH, @ws);
    DECLARE @year  INT = DATEPART(YEAR , @ws);

    -- Ensure table exists (optional guard)
    IF OBJECT_ID('dbo.RateLimitWindow', 'U') IS NULL
    BEGIN
        CREATE TABLE dbo.RateLimitWindow(
            CustomerId     INT         NOT NULL,
            WindowStartUtc DATETIME2(0) NOT NULL,
            CountInWindow  INT         NOT NULL DEFAULT 0,
            Month          INT         NOT NULL,
            Year           INT         NOT NULL,
            MonthlyCount   INT         NOT NULL DEFAULT 0,
            CONSTRAINT PK_RateLimit PRIMARY KEY(CustomerId, WindowStartUtc)
        );
    END;

    MERGE dbo.RateLimitWindow AS t
    USING (SELECT @CustomerId AS CustomerId, @ws AS WindowStartUtc) AS s
      ON t.CustomerId = s.CustomerId AND t.WindowStartUtc = s.WindowStartUtc
    WHEN MATCHED THEN
      UPDATE SET
        t.CountInWindow = t.CountInWindow + 1,
        t.Month         = @month,
        t.Year          = @year,
        t.MonthlyCount  = t.MonthlyCount + 1
    WHEN NOT MATCHED THEN
      INSERT (CustomerId, WindowStartUtc, CountInWindow, Month, Year, MonthlyCount)
      VALUES (@CustomerId, @ws, 1, @month, @year, 1);

    DECLARE @count   INT,
            @monthly INT;

    SELECT TOP (1)
        @count   = CountInWindow,
        @monthly = MonthlyCount
    FROM dbo.RateLimitWindow
    WHERE CustomerId = @CustomerId
      AND WindowStartUtc = @ws;

    IF @count > @MaxRps
    BEGIN
        SET @Allowed = 0;
        SET @Reason  = N'RPS';
        RETURN;
    END;

    IF @monthly > @MonthlyQuota
    BEGIN
        SET @Allowed = 0;
        SET @Reason  = N'MonthlyQuota';
        RETURN;
    END;

    SET @Allowed = 1;
    SET @Reason  = NULL;
END;
GO
USE [master]
GO
ALTER DATABASE [ApiGateway] SET  READ_WRITE 
GO
