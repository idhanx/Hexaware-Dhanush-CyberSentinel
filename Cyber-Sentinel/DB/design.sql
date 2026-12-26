CREATE DATABASE CyberSentinelDB;

CREATE TABLE Client(
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    CompanyName NVARCHAR(100)
    );

CREATE TABLE LogSource(
    SourceID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT,
    SourceName NVARCHAR(100),
    SourceType NVARCHAR(30),
    Status NVARCHAR(20) DEFAULT 'ACTIVE',
    CONSTRAINT LogSource_Client_FK
    FOREIGN KEY (ClientID) REFERENCES Client(ClientID) 
    );
    
CREATE TABLE Analyst(
    AnalystID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50),
    LastName NVARCHAR(50),
    Email  NVARCHAR(100) 
    CONSTRAINT Analyst_Email Unique(Email)
    );

CREATE TABLE SecurityEvent(
    EventID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceID INT,
    EventType NVARCHAR(50),
    Severity NVARCHAR(20),
    RawMessage NVARCHAR(500),
    OccurredAt DATETIME2(6)
    );

CREATE INDEX SecurityEvent_Index 
 ON SecurityEvent(SourceID,OccurredAt);

CREATE TABLE CorrelationRule(
    RuleID INT IDENTITY(1,1) PRIMARY KEY,
    RuleName NVARCHAR(100),
    PatternDescription NVARCHAR(300),
    WindowSeconds INT,
    Active BIT DEFAULT ('ACTIVE')
    )
CREATE TABLE Incident(
    IncidentID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT,
    RuleID INT,
    AssignedAnalystID INT,
    Severity NVARCHAR(20),
    RaisedAt DATETIME2(6),
    Status NVARCHAR(20) DEFAULT ('OPEN'),
   CONSTRAINT Incident_IncidentID_Fk
   FOREIGN KEY (ClientID) REFERENCES Client(ClientID),

   CONSTRAINT CorrelationRule_RuleID_Fk
   FOREIGN KEY (RuleID) REFERENCES CorrelationRule(RuleID),
   
   CONSTRAINT Assigned_AnalystID_FK
   FOREIGN KEY (AssignedAnalystID) REFERENCES Analyst(AnalystID)
  
);

