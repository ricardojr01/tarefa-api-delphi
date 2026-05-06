unit TarefaController;

interface

uses
  Horse, System.JSON, System.SysUtils, Tarefa, Factory, Interfaces;

type
  TTarefaController = class
  public
    class procedure RegisterRoutes;
    class procedure GetTarefas(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure GetTarefaById(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure PostTarefa(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure PutTarefaStatus(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure DeleteTarefa(Req: THorseRequest; Res: THorseResponse; Next: TProc);
  end;

implementation

uses System.Generics.Collections;

class procedure TTarefaController.RegisterRoutes;
begin
  THorse.Get('/tarefas', GetTarefas);
  THorse.Get('/tarefas/:id', GetTarefaById);
  THorse.Post('/tarefas', PostTarefa);
  THorse.Put('/tarefas/:id/status', PutTarefaStatus);
  THorse.Delete('/tarefas/:id', DeleteTarefa);
end;

class procedure TTarefaController.GetTarefas(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LLista: TObjectList<TTarefa>;
  LJSONArray: TJSONArray;
  LTarefa: TTarefa;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LLista := LDAO.ListarTodas;
  try
    LJSONArray := TJSONArray.Create;
    for LTarefa in LLista do
      LJSONArray.AddElement(LTarefa.ToJSONObject);

    Res.Send<TJSONArray>(LJSONArray);
  finally
    LLista.Free;
  end;
end;

class procedure TTarefaController.GetTarefaById(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LTarefa: TTarefa;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LTarefa := LDAO.ObterPorId(Req.Params['id'].ToInteger);
  if Assigned(LTarefa) then
  begin
    try
      Res.Send<TJSONObject>(LTarefa.ToJSONObject);
    finally
      LTarefa.Free;
    end;
  end
  else
    Res.Status(THTTPStatus.NotFound).Send('Tarefa não encontrada.');
end;

class procedure TTarefaController.PostTarefa(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LTarefa: TTarefa;
  LJSONObj: TJSONObject;
begin
  // Como estamos sem Jhonson, faremos o Parse Manual da String Body
  LJSONObj := TJSONObject.ParseJSONValue(Req.Body) as TJSONObject;
  if not Assigned(LJSONObj) then
  begin
    Res.Status(THTTPStatus.BadRequest).Send('JSON inválido no corpo da requisição.');
    Exit;
  end;

  LTarefa := TTarefa.Create;
  try
    try
      LTarefa.FromJSONObject(LJSONObj);
      LDAO := TDAOFactory.CreateTarefaDAO;
      LDAO.Inserir(LTarefa);
      Res.Status(THTTPStatus.Created).Send('Tarefa criada com sucesso.');
    except
      on E: Exception do
        Res.Status(THTTPStatus.InternalServerError).Send('Erro ao salvar tarefa: ' + E.Message);
    end;
  finally
    LTarefa.Free;
    LJSONObj.Free;
  end;
end;

class procedure TTarefaController.PutTarefaStatus(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LStatus: TTarefaStatus;
  LJSONObj: TJSONObject;
  LStatusVal: TJSONValue;
begin
  LJSONObj := TJSONObject.ParseJSONValue(Req.Body) as TJSONObject;
  if not Assigned(LJSONObj) then
  begin
    Res.Status(THTTPStatus.BadRequest).Send('JSON inválido.');
    Exit;
  end;

  try
    if LJSONObj.TryGetValue('status', LStatusVal) then
    begin
      LStatus := TTarefaStatus(LStatusVal.AsType<Integer>);
      LDAO := TDAOFactory.CreateTarefaDAO;
      LDAO.AtualizarStatus(Req.Params['id'].ToInteger, LStatus);
      Res.Status(THTTPStatus.NoContent);
    end
    else
    begin
      Res.Status(THTTPStatus.BadRequest).Send('Campo "status" é obrigatório.');
    end;
  finally
    LJSONObj.Free;
  end;
end;

class procedure TTarefaController.DeleteTarefa(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LDAO.Excluir(Req.Params['id'].ToInteger);
  Res.Status(THTTPStatus.NoContent);
end;

end.
