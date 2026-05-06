unit EstatisticaController;

interface

uses
  Horse, System.JSON, Factory, Interfaces;

type
  TEstatisticaController = class
  public
    class procedure RegisterRoutes;
    class procedure GetTotalTarefas(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure GetMediaPrioridade(Req: THorseRequest; Res: THorseResponse; Next: TProc);
    class procedure GetConcluidasUltimos7Dias(Req: THorseRequest; Res: THorseResponse; Next: TProc);
  end;

implementation

class procedure TEstatisticaController.RegisterRoutes;
begin
  THorse.Get('/tarefas/estatisticas/total', GetTotalTarefas);
  THorse.Get('/tarefas/estatisticas/mediaprioridade', GetMediaPrioridade);
  THorse.Get('/tarefas/estatisticas/concluidas', GetConcluidasUltimos7Dias);
end;

class procedure TEstatisticaController.GetTotalTarefas(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LJSON: TJSONObject;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LJSON := TJSONObject.Create;
  try
    LJSON.AddPair('total', TJSONNumber.Create(LDAO.ObterTotalTarefas));
    Res.Send<TJSONObject>(LJSON);
  except
    LJSON.Free;
    raise;
  end;
end;

class procedure TEstatisticaController.GetMediaPrioridade(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LJSON: TJSONObject;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LJSON := TJSONObject.Create;
  try
    LJSON.AddPair('media_prioridade', TJSONNumber.Create(LDAO.ObterMediaPrioridadePendentes));
    Res.Send<TJSONObject>(LJSON);
  except
    LJSON.Free;
    raise;
  end;
end;

class procedure TEstatisticaController.GetConcluidasUltimos7Dias(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LDAO: ITarefaDAO;
  LJSON: TJSONObject;
begin
  LDAO := TDAOFactory.CreateTarefaDAO;
  LJSON := TJSONObject.Create;
  try
    LJSON.AddPair('concluidas_7dias', TJSONNumber.Create(LDAO.ObterTotalConcluidasUltimos7Dias));
    Res.Send<TJSONObject>(LJSON);
  except
    LJSON.Free;
    raise;
  end;
end;

end.
