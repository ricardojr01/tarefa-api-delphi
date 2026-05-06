unit TarefaDAO;

interface

uses
  Interfaces, Tarefa, System.Generics.Collections, Data.DB, Data.Win.ADODB, System.SysUtils, System.Variants;

type
  { DAO de Tarefa otimizado para SQL Server usando ADO com Parâmetros }
  TTarefaDAO = class(TInterfacedObject, ITarefaDAO)
  private
    FDBConnection: IDBConnection;
    function CriarQuery: TADOQuery;
    function PreencherEntidade(AQuery: TADOQuery): TTarefa;
  public
    constructor Create(ADBConnection: IDBConnection);

    // CRUD
    function ListarTodas: TObjectList<TTarefa>;
    function ObterPorId(AId: Integer): TTarefa;
    procedure Inserir(ATarefa: TTarefa);
    procedure AtualizarStatus(AId: Integer; AStatus: TTarefaStatus);
    procedure Excluir(AId: Integer);

    // Desafio SQL - Consultas Analíticas (Otimizadas)
    function ObterTotalTarefas: Integer;
    function ObterMediaPrioridadePendentes: Double;
    function ObterTotalConcluidasUltimos7Dias: Integer;
  end;

implementation

{ TTarefaDAO }

constructor TTarefaDAO.Create(ADBConnection: IDBConnection);
begin
  inherited Create;
  FDBConnection := ADBConnection;
end;

function TTarefaDAO.CriarQuery: TADOQuery;
begin
  Result := TADOQuery.Create(nil);
  Result.Connection := TADOConnection(FDBConnection.GetConnection);
end;

function TTarefaDAO.PreencherEntidade(AQuery: TADOQuery): TTarefa;
begin
  Result := TTarefa.Create;
  try
    Result.Id := AQuery.FieldByName('Id').AsInteger;
    Result.Titulo := AQuery.FieldByName('Titulo').AsString;
    Result.Descricao := AQuery.FieldByName('Descricao').AsString;
    Result.Status := TTarefaStatus(AQuery.FieldByName('Status').AsInteger);
    Result.Prioridade := AQuery.FieldByName('Prioridade').AsInteger;
    Result.DataCriacao := AQuery.FieldByName('DataCriacao').AsDateTime;
    
    if not AQuery.FieldByName('DataConclusao').IsNull then
      Result.DataConclusao := AQuery.FieldByName('DataConclusao').AsDateTime
    else
      Result.DataConclusao := 0;
  except
    Result.Free;
    raise;
  end;
end;

function TTarefaDAO.ListarTodas: TObjectList<TTarefa>;
var
  LQuery: TADOQuery;
begin
  Result := TObjectList<TTarefa>.Create(True); // True para dar free nos objetos
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 'SELECT Id, Titulo, Descricao, Status, Prioridade, DataCriacao, DataConclusao FROM Tarefa ORDER BY Id DESC';
    LQuery.Open;
    while not LQuery.Eof do
    begin
      Result.Add(PreencherEntidade(LQuery));
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;
end;

function TTarefaDAO.ObterPorId(AId: Integer): TTarefa;
var
  LQuery: TADOQuery;
begin
  Result := nil;
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 'SELECT Id, Titulo, Descricao, Status, Prioridade, DataCriacao, DataConclusao FROM Tarefa WHERE Id = :Id';
    LQuery.Parameters.ParamByName('Id').Value := AId;
    LQuery.Open;
    if not LQuery.IsEmpty then
      Result := PreencherEntidade(LQuery);
  finally
    LQuery.Free;
  end;
end;

procedure TTarefaDAO.Inserir(ATarefa: TTarefa);
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 
      'INSERT INTO Tarefa (Titulo, Descricao, Status, Prioridade, DataCriacao, DataConclusao) ' +
      'VALUES (:Titulo, :Descricao, :Status, :Prioridade, :DataCriacao, :DataConclusao)';
      
    LQuery.Parameters.ParamByName('Titulo').Value := ATarefa.Titulo;
    LQuery.Parameters.ParamByName('Descricao').Value := ATarefa.Descricao;
    LQuery.Parameters.ParamByName('Status').Value := Ord(ATarefa.Status);
    LQuery.Parameters.ParamByName('Prioridade').Value := ATarefa.Prioridade;
    LQuery.Parameters.ParamByName('DataCriacao').Value := ATarefa.DataCriacao;
    
    if ATarefa.DataConclusao > 0 then
      LQuery.Parameters.ParamByName('DataConclusao').Value := ATarefa.DataConclusao
    else
      LQuery.Parameters.ParamByName('DataConclusao').Value := Null;

    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

procedure TTarefaDAO.AtualizarStatus(AId: Integer; AStatus: TTarefaStatus);
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 'UPDATE Tarefa SET Status = :Status, DataConclusao = :DataConclusao WHERE Id = :Id';
    LQuery.Parameters.ParamByName('Status').Value := Ord(AStatus);
    
    if AStatus = tsConcluida then
      LQuery.Parameters.ParamByName('DataConclusao').Value := Now
    else
      LQuery.Parameters.ParamByName('DataConclusao').Value := Null;
      
    LQuery.Parameters.ParamByName('Id').Value := AId;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

procedure TTarefaDAO.Excluir(AId: Integer);
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 'DELETE FROM Tarefa WHERE Id = :Id';
    LQuery.Parameters.ParamByName('Id').Value := AId;
    LQuery.ExecSQL;
  finally
    LQuery.Free;
  end;
end;

// ==========================================
// DESAFIO SQL
// ==========================================

function TTarefaDAO.ObterTotalTarefas: Integer;
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    LQuery.SQL.Text := 'SELECT COUNT(1) AS Total FROM Tarefa';
    LQuery.Open;
    Result := LQuery.FieldByName('Total').AsInteger;
  finally
    LQuery.Free;
  end;
end;

function TTarefaDAO.ObterMediaPrioridadePendentes: Double;
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    // Status 0 = tsPendente
    LQuery.SQL.Text := 'SELECT ISNULL(AVG(CAST(Prioridade AS FLOAT)), 0) AS MediaPrioridade FROM Tarefa WHERE Status = 0';
    LQuery.Open;
    Result := LQuery.FieldByName('MediaPrioridade').AsFloat;
  finally
    LQuery.Free;
  end;
end;

function TTarefaDAO.ObterTotalConcluidasUltimos7Dias: Integer;
var
  LQuery: TADOQuery;
begin
  LQuery := CriarQuery;
  try
    // Status 1 = tsConcluida
    LQuery.SQL.Text := 'SELECT COUNT(1) AS Qtd FROM Tarefa WHERE Status = 1 AND DataConclusao >= DATEADD(day, -7, GETDATE())';
    LQuery.Open;
    Result := LQuery.FieldByName('Qtd').AsInteger;
  finally
    LQuery.Free;
  end;
end;

end.
