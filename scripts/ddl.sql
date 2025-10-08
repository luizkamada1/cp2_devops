-- scripts/ddl.sql
-- DimDim - Azure SQL Database schema (master-detail)
CREATE TABLE Cliente (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Nome NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) UNIQUE,
    Telefone NVARCHAR(20)
);

CREATE TABLE Conta (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    NumeroConta NVARCHAR(20) NOT NULL,
    Saldo DECIMAL(18,2) DEFAULT 0,
    ClienteId INT NOT NULL,
    CONSTRAINT FK_Conta_Cliente FOREIGN KEY (ClienteId) REFERENCES Cliente(Id)
);

-- Optional seed for local/dev only
INSERT INTO Cliente (Nome, Email, Telefone) VALUES
('Ana Silva', 'ana.silva@example.com', '(11)90000-0001'),
('Bruno Pereira', 'bruno.pereira@example.com', '(11)90000-0002'),
('Carla Souza', 'carla.souza@example.com', '(11)90000-0003');

INSERT INTO Conta (NumeroConta, Saldo, ClienteId) VALUES
('0001-1', 1500.00, 1),
('0001-2', 250.00, 1),
('0002-1', 999.99, 2),
('0003-1', 100.00, 3),
('0003-2', 5000.00, 3);
