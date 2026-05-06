unit Tarefa;

interface

uses
  System.JSON, System.SysUtils, System.DateUtils;

type
  { Enum para Status da Tarefa }
  TTarefaStatus = (tsPendente = 0, tsConcluida = 1, tsCancelada = 2);

  { Entidade de Domínio }
  TTarefa = class
  private
    FId: Integer;
    FTitulo: string;
    FDescricao: string;
    FStatus: TTarefaStatus;
    FPrioridade: Integer;
    FDataCriacao: TDateTime;
    FDataConclusao: TDateTime;
    procedure SetStatus(const Value: TTarefaStatus);
    procedure SetPrioridade(const Value: Integer);
  public
    constructor Create;
    
    property Id: Integer read FId write FId;
    property Titulo: string read FTitulo write FTitulo;
    property Descricao: string read FDescricao write FDescricao;
    property Status: TTarefaStatus read FStatus write SetStatus;
    property Prioridade: Integer read FPrioridade write SetPrioridade;
    property DataCriacao: TDateTime read FDataCriacao write FDataCriacao;
    property DataConclusao: TDateTime read FDataConclusao write FDataConclusao;

    { Métodos de conversão JSON (Mapeamento Manual para Alta Performance) }
    function ToJSONObject: TJSONObject;
    procedure FromJSONObject(AJSON: TJSONObject);
  end;

implementation

{ TTarefa }

constructor TTarefa.Create;
begin
  FStatus := tsPendente;
  FDataCriacao := Now;
  FPrioridade := 1; // Prioridade mínima
  FDataConclusao := 0; // 0 significa null / não preenchido
end;

procedure TTarefa.FromJSONObject(AJSON: TJSONObject);
var
  LValue: TJSONValue;
begin
  if AJSON = nil then Exit;

  if AJSON.TryGetValue('id', LValue) then
    FId := LValue.AsType<Integer>;

  if AJSON.TryGetValue('titulo', LValue) then
    FTitulo := LValue.Value;

  if AJSON.TryGetValue('descricao', LValue) then
    FDescricao := LValue.Value;

  if AJSON.TryGetValue('status', LValue) then
    FStatus := TTarefaStatus(LValue.AsType<Integer>);

  if AJSON.TryGetValue('prioridade', LValue) then
    FPrioridade := LValue.AsType<Integer>;

  // Leitura de datas em formato ISO8601
  if AJSON.TryGetValue('data_criacao', LValue) then
  begin
    if LValue.Value <> '' then
      FDataCriacao := ISO8601ToDate(LValue.Value);
  end;

  if AJSON.TryGetValue('data_conclusao', LValue) then
  begin
    if LValue.Value <> '' then
      FDataConclusao := ISO8601ToDate(LValue.Value)
    else
      FDataConclusao := 0;
  end;
end;

procedure TTarefa.SetPrioridade(const Value: Integer);
begin
  if (Value < 1) or (Value > 5) then
    raise EArgumentException.Create('A prioridade deve estar entre 1 e 5.');
  FPrioridade := Value;
end;

procedure TTarefa.SetStatus(const Value: TTarefaStatus);
begin
  FStatus := Value;
  if FStatus = tsConcluida then
    FDataConclusao := Now;
end;

function TTarefa.ToJSONObject: TJSONObject;
begin
  Result := TJSONObject.Create;
  try
    Result.AddPair('id', TJSONNumber.Create(FId));
    Result.AddPair('titulo', FTitulo);
    Result.AddPair('descricao', FDescricao);
    Result.AddPair('status', TJSONNumber.Create(Ord(FStatus)));
    Result.AddPair('prioridade', TJSONNumber.Create(FPrioridade));
    
    if FDataCriacao > 0 then
      Result.AddPair('data_criacao', DateToISO8601(FDataCriacao))
    else
      Result.AddPair('data_criacao', TJSONNull.Create);

    if FDataConclusao > 0 then
      Result.AddPair('data_conclusao', DateToISO8601(FDataConclusao))
    else
      Result.AddPair('data_conclusao', TJSONNull.Create);

  except
    Result.Free;
    raise;
  end;
end;

end.
