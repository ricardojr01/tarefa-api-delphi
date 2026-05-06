unit DBConnection;

interface

uses
  Interfaces, Data.DB, Data.Win.ADODB, System.SysUtils, Winapi.ActiveX;

type
  { Implementação concreta da Conexão usando ADO para SQL Server }
  TDBConnection = class(TInterfacedObject, IDBConnection)
  private
    FConnection: TADOConnection;
  public
    constructor Create;
    destructor Destroy; override;
    
    function GetConnection: TCustomConnection;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
  end;

implementation

{ TDBConnection }

constructor TDBConnection.Create;
begin
  inherited Create;

  // Como o Horse atende requisições em Threads separadas,
  // o COM deve ser inicializado por Thread antes de usar o ADO.
  CoInitialize(nil);

  FConnection := TADOConnection.Create(nil);
  
  // Configuração OLE DB nativa para SQL Server (SQLNCLI11 ou MSOLEDBSQL)
  // Utilizando o Provider OLE DB para SQL Server que vem com o Windows (SQLOLEDB)
  FConnection.ConnectionString :=
    'Provider=SQLOLEDB.1;Integrated Security=SSPI;Persist Security Info=False;' +
    'Initial Catalog=TarefaDB;Data Source=.\SQLEXPRESS';
  
  FConnection.LoginPrompt := False;
  
  // Conecta ao instanciar
  FConnection.Connected := True;
end;

destructor TDBConnection.Destroy;
begin
  if FConnection.Connected then
    FConnection.Connected := False;
  FConnection.Free;

  // Desfaz a inicialização COM para esta Thread
  CoUninitialize;

  inherited;
end;

function TDBConnection.GetConnection: TCustomConnection;
begin
  Result := FConnection;
end;

procedure TDBConnection.StartTransaction;
begin
  if not FConnection.InTransaction then
    FConnection.BeginTrans;
end;

procedure TDBConnection.Commit;
begin
  if FConnection.InTransaction then
    FConnection.CommitTrans;
end;

procedure TDBConnection.Rollback;
begin
  if FConnection.InTransaction then
    FConnection.RollbackTrans;
end;

end.
