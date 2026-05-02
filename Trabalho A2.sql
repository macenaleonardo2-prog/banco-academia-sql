-- ===========================
-- CRIAÇÃO DO BANCO DE DADOS
-- ===========================
CREATE DATABASE IF NOT EXISTS AcademiaFit
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE AcademiaFit;

-- ===========================
-- CRIAÇÃO DE TABELAS
-- ===========================

-- Armazena os dados de login e identificação de todos os usuários do sistema,
-- como alunos, professores, nutricionistas, recepcionistas e administradores.
CREATE TABLE Usuario (
    idUsuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(255) NOT NULL,
    tipo ENUM('aluno','professor','nutricionista','recepcionista','admin') NOT NULL
);

-- Guarda informações pessoais e de contato dos alunos,
-- vinculando cada aluno a um usuário do sistema.
CREATE TABLE Aluno (
    idAluno INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) UNIQUE NOT NULL,
    telefone VARCHAR(15),
    email VARCHAR(100) UNIQUE NOT NULL,
    data_nascimento DATE,
    endereco VARCHAR(150),
    idUsuario INT UNIQUE,
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario)
);

-- Armazena dados dos professores, incluindo suas especialidades e contatos,
-- e relaciona cada professor ao respectivo usuário.
CREATE TABLE Professor (
    idProfessor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    especialidade VARCHAR(100),
    telefone VARCHAR(15),
    email VARCHAR(100) UNIQUE NOT NULL,
    idUsuario INT UNIQUE,
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario)
);

-- Contém informações dos nutricionistas, como nome, CRN e contatos,
-- relacionando-os à tabela de usuários.
CREATE TABLE Nutricionista (
    idNutricionista INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    crn CHAR(11) UNIQUE,
    telefone VARCHAR(15),
    email VARCHAR(100) UNIQUE NOT NULL,
    idUsuario INT UNIQUE,
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario)
);

-- Armazena dados das recepcionistas, como nome, CPF, telefone e e-mail,
-- associando cada uma a um usuário do sistema.
CREATE TABLE Recepcionista (
    idRecepcionista INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) UNIQUE,
    telefone VARCHAR(15),
    email VARCHAR(100) UNIQUE NOT NULL,
    idUsuario INT UNIQUE,
    FOREIGN KEY (idUsuario) REFERENCES Usuario(idUsuario)
);

-- Define os planos de assinatura oferecidos pela academia,
-- com nome, valor e duração em meses.
CREATE TABLE PlanoAssinatura (
    idPlano INT AUTO_INCREMENT PRIMARY KEY,
    nomePlano ENUM('Mensal','Trimestral','Anual','Premium', 'fitpass') NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    duracaoMeses INT NOT NULL
);

-- Registra os pagamentos feitos pelos alunos,
-- vinculando cada pagamento a um aluno e a um plano de assinatura.
CREATE TABLE Pagamento (
    idPagamento INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT NOT NULL,
    idPlano INT NOT NULL,
    dataPagamento DATE,
    valorPago DECIMAL(10,2),
    status ENUM('pago','pendente','atrasado') DEFAULT 'pendente',
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno),
    FOREIGN KEY (idPlano) REFERENCES PlanoAssinatura(idPlano)
);

-- Cadastra os equipamentos da academia,
-- contendo nome, descrição, status e categoria.
CREATE TABLE Equipamento (
    idEquipamento INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    status ENUM('ativo','inativo','em_manutencao') DEFAULT 'ativo',
    categoria VARCHAR(50)
);

-- Registra as manutenções realizadas nos equipamentos,
-- informando data, descrição e responsável.
CREATE TABLE Manutencao (
    idManutencao INT AUTO_INCREMENT PRIMARY KEY,
    idEquipamento INT NOT NULL,
    data DATE,
    descricao TEXT,
    responsavel VARCHAR(100),
    FOREIGN KEY (idEquipamento) REFERENCES Equipamento(idEquipamento)
);

-- Define os tipos de aulas coletivas disponíveis,
-- com nome, descrição e duração.
CREATE TABLE AulaColetiva (
    idAula INT AUTO_INCREMENT PRIMARY KEY,
    nomeAula VARCHAR(100) NOT NULL,
    descricao TEXT,
    duracao INT
);

-- Cria turmas associadas às aulas coletivas,
-- com horário e capacidade máxima de alunos.
CREATE TABLE Turma (
    idTurma INT AUTO_INCREMENT PRIMARY KEY,
    idAula INT NOT NULL,
    horario TIME,
    capacidade INT,
    FOREIGN KEY (idAula) REFERENCES AulaColetiva(idAula)
);

-- Relaciona alunos às turmas em que estão matriculados,
-- registrando também a data de inscrição.
CREATE TABLE AlunoTurma (
    idAluno INT NOT NULL,
    idTurma INT NOT NULL,
    dataInscricao DATE,
    PRIMARY KEY (idAluno, idTurma),
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno),
    FOREIGN KEY (idTurma) REFERENCES Turma(idTurma)
);

-- Relaciona professores às turmas que eles ministram.
CREATE TABLE ProfessorTurma (
    idProfessor INT NOT NULL,
    idTurma INT NOT NULL,
    PRIMARY KEY (idProfessor, idTurma),
    FOREIGN KEY (idProfessor) REFERENCES Professor(idProfessor),
    FOREIGN KEY (idTurma) REFERENCES Turma(idTurma)
);

-- Registra o check-in dos alunos na academia,
-- com data e hora de entrada.
CREATE TABLE Checkin (
    idCheckin INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT NOT NULL,
    dataHora DATETIME NOT NULL,
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno)
);

-- Armazena avaliações físicas feitas pelos professores nos alunos,
-- incluindo data e observações.
CREATE TABLE AvaliacaoFisica (
    idAvaliacao INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT NOT NULL,
    idProfessor INT NOT NULL,
    data DATE,
    observacoes TEXT,
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno),
    FOREIGN KEY (idProfessor) REFERENCES Professor(idProfessor)
);

-- Contém as medidas corporais coletadas em cada avaliação física,
-- como peso, altura, percentual de gordura e IMC.
CREATE TABLE MedidasCorporais (
    idMedida INT AUTO_INCREMENT PRIMARY KEY,
    idAvaliacao INT NOT NULL,
    peso DECIMAL(5,2),
    altura DECIMAL(4,2),
    percentualGordura DECIMAL(5,2),
    imc DECIMAL(5,2),
    FOREIGN KEY (idAvaliacao) REFERENCES AvaliacaoFisica(idAvaliacao)
);

-- Registra consultas nutricionais entre alunos e nutricionistas,
-- incluindo data e observações.
CREATE TABLE ConsultaNutricional (
    idConsulta INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT NOT NULL,
    idNutricionista INT NOT NULL,
    data DATE,
    observacoes TEXT,
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno),
    FOREIGN KEY (idNutricionista) REFERENCES Nutricionista(idNutricionista)
);

-- Define planos de treino criados pelos professores,
-- com nome e objetivo.
CREATE TABLE PlanoTreino (
    idPlanoTreino INT AUTO_INCREMENT PRIMARY KEY,
    idProfessor INT NOT NULL,
    nome VARCHAR(100),
    objetivo VARCHAR(100),
    FOREIGN KEY (idProfessor) REFERENCES Professor(idProfessor)
);

-- Liga um plano de treino a um aluno,
-- indicando o período de validade (início e fim).
CREATE TABLE FichaTreino (
    idFicha INT AUTO_INCREMENT PRIMARY KEY,
    idAluno INT NOT NULL,
    idPlanoTreino INT NOT NULL,
    dataInicio DATE,
    dataFim DATE,
    FOREIGN KEY (idAluno) REFERENCES Aluno(idAluno),
    FOREIGN KEY (idPlanoTreino) REFERENCES PlanoTreino(idPlanoTreino)
);

-- Armazena os exercícios disponíveis,
-- com nome, descrição e grupo muscular trabalhado.
CREATE TABLE Exercicio (
    idExercicio INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    grupoMuscular VARCHAR(50)
);

-- Relaciona exercícios a fichas de treino,
-- especificando séries, repetições e carga.
CREATE TABLE ExercicioFicha (
    idExercicioFicha INT AUTO_INCREMENT PRIMARY KEY,
    idExercicio INT NOT NULL,
    idFicha INT NOT NULL,
    series INT,
    repeticoes INT,
    carga DECIMAL(5,2),
    FOREIGN KEY (idExercicio) REFERENCES Exercicio(idExercicio),
    FOREIGN KEY (idFicha) REFERENCES FichaTreino(idFicha)
);

-- ===========================
-- INSERÇÃO DE DADOS 
-- ===========================

-- Inserindo usuários do sistema (alunos, professores, nutricionista, recepcionista e admin)
INSERT INTO Usuario (idUsuario, nome, email, senha, tipo) VALUES
(1, 'Lucas Silva', 'lucas.aluno1@gmail.com', 'Lx7$2vPq', 'aluno'),
(2, 'Mariana Costa', 'mariana.aluno2@hotmail.com', 'M8!gTr4K', 'aluno'),
(3, 'Rafaela Souza', 'rafaela.aluno3@gmail.com', 'R9@pHj2X', 'aluno'),
(4, 'Thiago Pereira', 'thiago.aluno4@yahoo.com.br', 'T6#vBn8Y', 'aluno'),
(5, 'Patricia Gomes', 'patricia.aluno5@gmail.com', 'P5$kLs3Q', 'aluno'),
(6, 'Carlos Alberto', 'carlos.prof@gmail.com', 'C2!dWr9Z', 'professor'),
(7, 'Fernanda Melo', 'fernanda.prof@hotmail.com', 'F7#jKm1X', 'professor'),
(8, 'Natasha Ribeiro', 'natasha.nutri@gmail.com', 'N4$gLp6Y', 'nutricionista'),
(9, 'Sandra Recepcao', 'sandra.recepcao@gmail.com', 'S3!tWq7V', 'recepcionista'),
(10,'Admin Sistema', 'admin@academiafit.com', 'A1#zXv9P', 'admin');


-- Inserindo alunos e vinculando com seus respectivos usuários
INSERT INTO Aluno (idAluno, nome, cpf, telefone, email, data_nascimento, endereco, idUsuario) VALUES
(1, 'Lucas Silva', '12345678901', '55419990001', 'lucas.aluno1@gmail.com', '1996-03-12', 'Rua A, 123', 1),
(2, 'Mariana Costa', '23456789012', '55419990002', 'mariana.aluno2@hotmail.com', '1992-07-25', 'Rua B, 45', 2),
(3, 'Rafaela Souza', '34567890123', '55419990003', 'rafaela.aluno3@gmail.com', '1988-11-02', 'Av. C, 88', 3),
(4, 'Thiago Pereira', '45678901234', '554199234506', 'thiago.aluno4@yahoo.com.br', '1999-01-05', 'Rua D, 10', 4),
(5, 'Patricia Gomes', '56789012345', '554199900051', 'patricia.aluno5@gmail.com', '1990-06-30', 'Rua E, 5', 5);


-- Inserindo professores vinculados aos usuários
INSERT INTO Professor (idProfessor, nome, especialidade, telefone, email, idUsuario) VALUES
(1, 'Carlos Alberto', 'Musculação', '554198888001', 'carlos.prof@gmail.com', 6),
(2, 'Fernanda Melo', 'Pilates e Alongamento', '554198888002', 'fernanda.prof@hotmail.com', 7);


-- Inserindo nutricionista
INSERT INTO Nutricionista (idNutricionista, nome, crn, telefone, email, idUsuario) VALUES
(1, 'Natasha Ribeiro', 'CRN1234567', '5511977770001', 'natasha.nutri@gmail.com', 8);


-- Inserindo recepcionista
INSERT INTO Recepcionista (idRecepcionista, nome, cpf, telefone, email, idUsuario) VALUES
(1, 'Sandra Recepcao', '67890123456', '554196666043', 'sandra.recepcao@gmail.com', 9);


-- Inserindo planos de assinatura disponíveis
INSERT INTO PlanoAssinatura (idPlano, nomePlano, valor, duracaoMeses) VALUES
(1, 'Mensal', 120.00, 1),
(2, 'Trimestral', 320.00, 3),
(3, 'Anual', 1000.00, 12),
(4, 'Premium', 1500.00, 12),
(5, 'FitPass', 90.00, 1);


-- Inserindo registros de pagamento realizados pelos alunos
INSERT INTO Pagamento (idPagamento, idAluno, idPlano, dataPagamento, valorPago, status) VALUES
(1, 1, 1, '2025-09-01', 120.00, 'pago'),
(2, 2, 2, '2025-08-15', 320.00, 'pago'),
(3, 3, 3, '2025-01-05', 1000.00, 'pago'),
(4, 4, 5, '2025-10-01', 90.00, 'pendente'),
(5, 5, 4, '2025-07-20', 1500.00, 'pago');


-- Inserindo equipamentos disponíveis na academia
INSERT INTO Equipamento (idEquipamento, nome, descricao, status, categoria) VALUES
(1, 'Esteira Pro 3000', 'Esteira com inclinação e monitor', 'ativo', 'Cardio'),
(2, 'Bicicleta Ergométrica', 'Modelo vertical', 'ativo', 'Cardio'),
(3, 'Banco Plano/Inclinado', 'Banco ajustável', 'ativo', 'Musculação'),
(4, 'Supino', 'Máquina supino guiado', 'em_manutencao', 'Musculação'),
(5, 'Barra Olímpica', 'Barra 20kg', 'ativo', 'Acessórios');


-- Inserindo manutenções realizadas nos equipamentos
INSERT INTO Manutencao (idManutencao, idEquipamento, data, descricao, responsavel) VALUES
(1, 4, '2025-10-10', 'Substituição do motor - verificação', 'Equipe Técnica A'),
(2, 2, '2025-09-01', 'Revisão dos rolamentos', 'Equipe Técnica B');


-- Inserindo aulas coletivas oferecidas
INSERT INTO AulaColetiva (idAula, nomeAula, descricao, duracao) VALUES
(1, 'Spinning', 'Aula intensa de bicicleta', 45),
(2, 'Yoga', 'Alongamento e respiração', 60),
(3, 'HIIT', 'Treino intervalado de alta intensidade', 30);


-- Inserindo turmas de aulas com horários e capacidade
INSERT INTO Turma (idTurma, idAula, horario, capacidade) VALUES
(1, 1, '07:00:00', 20),
(2, 2, '09:00:00', 15),
(3, 3, '18:30:00', 25);


-- Vinculando alunos às turmas
INSERT INTO AlunoTurma (idAluno, idTurma, dataInscricao) VALUES
(1, 1, '2025-01-10'),
(2, 1, '2025-02-15'),
(3, 2, '2025-03-01'),
(4, 3, '2025-06-20'),
(5, 3, '2025-07-12');


-- Associando professores às turmas
INSERT INTO ProfessorTurma (idProfessor, idTurma) VALUES
(1, 1),
(2, 2),
(1, 3);


-- Registrando check-ins realizados pelos alunos
INSERT INTO Checkin (idCheckin, idAluno, dataHora) VALUES
(1, 1, '2025-10-20 07:02:00'),
(2, 2, '2025-10-20 07:05:00'),
(3, 3, '2025-10-20 09:10:00'),
(4, 4, '2025-10-20 18:25:00'),
(5, 5, '2025-10-20 18:27:00');


-- Inserindo avaliações físicas realizadas pelos professores
INSERT INTO AvaliacaoFisica (idAvaliacao, idAluno, idProfessor, data, observacoes) VALUES
(1, 1, 1, '2025-01-10', 'Bom condicionamento inicial.'),
(2, 2, 1, '2025-02-20', 'Necessita foco em resistência.'),
(3, 3, 2, '2025-03-05', 'Boa flexibilidade.'),
(4, 4, 1, '2025-06-21', 'Acompanhamento mensal recomendado.'),
(5, 5, 2, '2025-07-15', 'Atenção à postura.');


-- Inserindo medidas corporais vinculadas às avaliações físicas
INSERT INTO MedidasCorporais (idMedida, idAvaliacao, peso, altura, percentualGordura, imc) VALUES
(1, 1, 78.50, 1.78, 18.5, 24.78),
(2, 2, 68.00, 1.65, 22.0, 24.98),
(3, 3, 62.00, 1.60, 20.0, 24.22),
(4, 4, 85.00, 1.82, 24.0, 25.66),
(5, 5, 70.00, 1.70, 19.0, 24.22);


-- Inserindo consultas nutricionais realizadas
INSERT INTO ConsultaNutricional (idConsulta, idAluno, idNutricionista, data, observacoes) VALUES
(1, 1, 1, '2025-01-11', 'Plano alimentar inicial.'),
(2, 2, 1, '2025-02-21', 'Ajustar consumo de carboidrato.'),
(3, 3, 1, '2025-03-06', 'Hidratação e suplementação.'),
(4, 4, 1, '2025-06-22', 'Planilha de refeições enviada.'),
(5, 5, 1, '2025-07-16', 'Acompanhamento em 30 dias.');


-- Inserindo planos de treino criados pelos professores
INSERT INTO PlanoTreino (idPlanoTreino, idProfessor, nome, objetivo) VALUES
(1, 1, 'Força Básica', 'Ganho de força geral'),
(2, 2, 'Alongamento e Core', 'Melhorar flexibilidade e postura');


-- Inserindo fichas de treino associadas aos alunos e planos
INSERT INTO FichaTreino (idFicha, idAluno, idPlanoTreino, dataInicio, dataFim) VALUES
(1, 1, 1, '2025-01-10', '2025-04-10'),
(2, 2, 1, '2025-02-15', '2025-05-15'),
(3, 3, 2, '2025-03-05', '2025-06-05'),
(4, 4, 1, '2025-06-21', '2025-09-21'),
(5, 5, 2, '2025-07-02', '2025-10-15');


-- Inserindo exercícios disponíveis
INSERT INTO Exercicio (idExercicio, nome, descricao, grupoMuscular) VALUES
(1, 'Supino Reto', 'Supino com barra', 'Peito'),
(2, 'Agachamento', 'Agachamento livre', 'Perna'),
(3, 'Remada Curvada', 'Remada com barra', 'Costa'),
(4, 'Rosca Direta', 'Rosca com barra', 'Bíceps'),
(5, 'Prancha', 'Isometria de core', 'Core');


-- Relacionando exercícios às fichas de treino
INSERT INTO ExercicioFicha (idExercicioFicha, idExercicio, idFicha, series, repeticoes, carga) VALUES
(1, 1, 1, 4, 8, 60.00),
(2, 2, 1, 4, 6, 100.00),
(3, 5, 3, 3, 1, 0.00),
(4, 4, 2, 3, 10, 30.00),
(5, 3, 4, 4, 8, 70.00);

-- ===========================
-- CONSULTAS (ATENDENDO AS 10 NECESSIDADES)
-- ===========================

-- ===========================
-- CONSULTAS (ATENDENDO AS 10 NECESSIDADES)
-- ===========================

-- Necessidade 1: Listar alunos com seus planos de assinatura e valor pago
-- Esta consulta exibe o nome do aluno, o plano que ele possui, o valor pago e o status do pagamento.
SELECT 
    A.nome AS Aluno,
    P.nomePlano AS Plano,
    Pg.valorPago AS ValorPago,
    Pg.status AS StatusPagamento
FROM 
    Aluno A
JOIN 
    Pagamento Pg ON Pg.idAluno = A.idAluno
JOIN 
    PlanoAssinatura P ON P.idPlano = Pg.idPlano
ORDER BY 
    A.nome;

-- Necessidade 2: Total pago de cada aluno
-- Mostra quanto cada aluno já pagou somando todos os pagamentos realizados.
SELECT 
    A.nome AS Aluno,
    SUM(Pg.valorPago) AS TotalPago
FROM 
    Aluno A
JOIN 
    Pagamento Pg ON Pg.idAluno = A.idAluno
GROUP BY 
    A.nome
ORDER BY 
    TotalPago DESC;

-- Necessidade 3: Quantidade de alunos inscritos em cada aula coletiva
-- Retorna o nome da aula e quantos alunos estão inscritos em cada uma.
SELECT 
    AC.nomeAula AS AulaColetiva,
    COUNT(AT.idAluno) AS QuantidadeAlunos
FROM 
    AulaColetiva AC
JOIN 
    Turma T ON T.idAula = AC.idAula
LEFT JOIN 
    AlunoTurma AT ON AT.idTurma = T.idTurma
GROUP BY 
    AC.nomeAula
ORDER BY 
    QuantidadeAlunos DESC;

-- ===========================
-- ATUALIZAÇÕES E EXCLUSÕES (UPDATE e DELETE)
-- ===========================

-- Necessidade 4: Aumentar em R$50,00 a carga de todos os exercícios do grupo "Perna" 
-- que já possuem carga registrada (evitando afetar exercícios de alongamento ou isometria).
UPDATE ExercicioFicha ef
JOIN Exercicio e ON ef.idExercicio = e.idExercicio
SET 
    ef.carga = ef.carga + 50.00
WHERE 
    e.grupoMuscular = 'Perna'
    AND ef.carga > 0.00;

---------------------------------------------------------

-- Necessidade 5: Alterar status de pagamentos de "pendente" para "atrasado"
-- quando o pagamento está vencido há mais de 30 dias.
SET SQL_SAFE_UPDATES = 0;

UPDATE Pagamento
SET status = 'atrasado'
WHERE status = 'pendente'
  AND dataPagamento < DATE_SUB(CURDATE(), INTERVAL 30 DAY);

---------------------------------------------------------

-- Necessidade 6: Excluir registros de check-ins muito antigos (mais de 2 anos)
-- para manter o banco de dados otimizado e apenas com histórico recente.
DELETE FROM Checkin
WHERE 
    dataHora < DATE_SUB(CURDATE(), INTERVAL 2 YEAR);

-- ===========================
-- NECESSIDADES ANALÍTICAS
-- 4 consultas complexas com JOINs, agregações e filtros
-- ===========================

-- Necessidade 7: Listar cada aluno, seu professor e a quantidade de exercícios na ficha de treino
-- Explicação: relaciona FichaTreino -> PlanoTreino -> Professor e conta os exercícios na Ficha.
SELECT 
    A.idAluno,
    A.nome AS Aluno,
    P.idProfessor,
    P.nome AS Professor,
    COUNT(EF.idExercicio) AS QuantidadeExercicios
FROM FichaTreino FT
JOIN Aluno A ON FT.idAluno = A.idAluno
JOIN PlanoTreino PT ON FT.idPlanoTreino = PT.idPlanoTreino
JOIN Professor P ON PT.idProfessor = P.idProfessor
JOIN ExercicioFicha EF ON EF.idFicha = FT.idFicha
GROUP BY A.idAluno, A.nome, P.idProfessor, P.nome
ORDER BY A.nome;


-- Necessidade 8: Calcular a média de carga por professor considerando todos os treinos dele
-- Explicação: junta as fichas dos planos do professor e calcula AVG das cargas dos exercícios.
SELECT 
    P.idProfessor,
    P.nome AS Professor,
    AVG(EF.carga) AS MediaCarga
FROM FichaTreino FT
JOIN PlanoTreino PT ON FT.idPlanoTreino = PT.idPlanoTreino
JOIN Professor P ON PT.idProfessor = P.idProfessor
JOIN ExercicioFicha EF ON EF.idFicha = FT.idFicha
GROUP BY P.idProfessor, P.nome
ORDER BY MediaCarga DESC;


-- Necessidade 9: Listar turmas com horário, número de alunos inscritos (mesmo que zero) e professor responsável
-- Explicação: usa LEFT JOIN em AlunoTurma para contar também turmas sem alunos; usa COUNT(DISTINCT) para evitar duplicatas.
SELECT
    T.idTurma,
    T.horario,
    COALESCE(P.nome, 'Sem professor') AS Professor,
    COUNT(DISTINCT AT.idAluno) AS QuantidadeAlunos
FROM Turma T
LEFT JOIN AlunoTurma AT ON AT.idTurma = T.idTurma
LEFT JOIN ProfessorTurma PTU ON PTU.idTurma = T.idTurma
LEFT JOIN Professor P ON P.idProfessor = PTU.idProfessor
GROUP BY T.idTurma, T.horario, P.idProfessor, P.nome
ORDER BY QuantidadeAlunos DESC, T.horario;


-- Necessidade 10: Mostrar total de exercícios por grupo muscular por ficha de treino,
-- somente quando a carga usada for maior que 50 (kg)
-- Explicação: soma a carga e conta exercícios por grupo muscular, filtrando por carga>50.
SELECT 
    FT.idFicha,
    E.grupoMuscular,
    COUNT(EF.idExercicio) AS TotalExercicios,
    SUM(EF.carga) AS CargaTotal
FROM FichaTreino FT
JOIN ExercicioFicha EF ON EF.idFicha = FT.idFicha
JOIN Exercicio E ON E.idExercicio = EF.idExercicio
WHERE EF.carga > 50.00
GROUP BY FT.idFicha, E.grupoMuscular
HAVING COUNT(EF.idExercicio) > 0
ORDER BY FT.idFicha, CargaTotal DESC;



