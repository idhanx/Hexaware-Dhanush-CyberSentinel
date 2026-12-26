CREATE DATABASE CyberSentinelDB;

CREATE TABLE Client(
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    CompanyName VARCHAR(100)
    );

CREATE TABLE LogSource(
    SourceID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT,
    SourceName NVARCHAR(100),
    SourceType VARCHAR(30),
    Status VARCHAR(20) DEFAULT 'ACTIVE',
    CONSTRAINT LogSource_Client_FK
    FOREIGN KEY (ClientID) REFERENCES Client(ClientID) 
    );
    
CREATE TABLE Analyst(
    AnalystID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email  VARCHAR(100) 
    CONSTRAINT Analyst_Email Unique(Email)
    );

CREATE TABLE SecurityEvent(
    EventID BIGINT IDENTITY(1,1) PRIMARY KEY,
    SourceID INT,
    EventType VARCHAR(50),
    Severity VARCHAR(20),
    RawMessage VARCHAR(500),
    OccurredAt DATETIME2(6)
    );

CREATE INDEX SecurityEvent_Index 
 ON SecurityEvent(SourceID,OccurredAt);

CREATE TABLE CorrelationRule(
    RuleID INT IDENTITY(1,1) PRIMARY KEY,
    RuleName VARCHAR(100),
    PatternDescription VARCHAR(300),
    WindowSeconds INT,
    Active BIT DEFAULT ('ACTIVE')
    )
CREATE TABLE Incident(
    IncidentID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT,
    RuleID INT,
    AssignedAnalystID INT,
    Severity VARCHAR(20),
    RaisedAt DATETIME2(6),
    Status VARCHAR(20) DEFAULT ('OPEN'),
   CONSTRAINT Incident_IncidentID_Fk
   FOREIGN KEY (ClientID) REFERENCES Client(ClientID),

   CONSTRAINT CorrelationRule_RuleID_Fk
   FOREIGN KEY (RuleID) REFERENCES CorrelationRule(RuleID),
   
   CONSTRAINT Assigned_AnalystID_FK
   FOREIGN KEY (AssignedAnalystID) REFERENCES Analyst(AnalystID)
  
);

