unit Factory;

interface

uses
  Interfaces, DBConnection, TarefaDAO;

type
  { Abstract Factory: Ponto central para criação de abstrações, garantindo
    Inversão de Controle e Injeção de Dependências }
  TDAOFactory = class
  public
    // Cria uma nova conexão concreta encapsulada pela interface
    class function CreateDBConnection: IDBConnection;
    
    // Cria o DAO injetando a conexão automaticamente
    class function CreateTarefaDAO(AConnection: IDBConnection = nil): ITarefaDAO;
  end;

implementation

{ TDAOFactory }

class function TDAOFactory.CreateDBConnection: IDBConnection;
begin
  Result := TDBConnection.Create;
end;

class function TDAOFactory.CreateTarefaDAO(AConnection: IDBConnection = nil): ITarefaDAO;
begin
  if AConnection = nil then
    AConnection := CreateDBConnection;
    
  Result := TTarefaDAO.Create(AConnection);
end;

end.
