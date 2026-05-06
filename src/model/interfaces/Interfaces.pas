unit Interfaces;

interface

uses
  System.Generics.Collections, Data.DB, Tarefa, Data.Win.ADODB;

type
  { Contrato para a conexão com o banco de dados }
  IDBConnection = interface
    ['{8A502DC0-3D06-4A9B-8B53-7F2A2A829391}']
    function GetConnection: TCustomConnection;
    procedure StartTransaction;
    procedure Commit;
    procedure Rollback;
  end;

  { Contrato para o Data Access Object de Tarefa }
  IDAO = interface
  ['{9C2BD0EE-240D-405A-A550-F63CB4D6D243}']
    function CriarQuery: TADOQuery;
  end;

  ITarefaDAO = interface(IDAO)
    ['{1F64E3E3-13E5-46AB-9B7C-54D0907C2E4C}']
    
    // CRUD
    function ListarTodas: TObjectList<TTarefa>;
    function ObterPorId(AId: Integer): TTarefa;
    procedure Inserir(ATarefa: TTarefa);
    procedure AtualizarStatus(AId: Integer; AStatus: TTarefaStatus);
    procedure Excluir(AId: Integer);

    // Desafio SQL
    function ObterTotalTarefas: Integer;
    function ObterMediaPrioridadePendentes: Double;
    function ObterTotalConcluidasUltimos7Dias: Integer;
  end;

implementation

end.
