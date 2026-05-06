unit DAO;

interface

uses
  Interfaces, Data.Win.ADODB;

type
  TDAO = class(TInterfacedObject, IDAO)
  private
    FDBConnection: IDBConnection;
  protected
    function CriarQuery: TADOQuery;
  public
    constructor Create(ADBConnection: IDBConnection); virtual;
  end;

implementation

{ TDAO }

constructor TDAO.Create(ADBConnection: IDBConnection);
begin
  inherited Create;

  FDBConnection := ADBConnection;
end;

function TDAO.CriarQuery: TADOQuery;
begin
  Result := TADOQuery.Create(nil);
  Result.Connection := TADOConnection(FDBConnection.GetConnection);
end;

end.
