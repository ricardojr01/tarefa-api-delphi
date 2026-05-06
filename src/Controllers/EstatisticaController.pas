unit EstatisticaController;

interface

uses
  Horse, System.JSON, Factory, Interfaces, Controller;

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
begin
  TController.SendJSONObject(Res,
    procedure(AJSONObject: TJSONObject)
    var
      LDAO: ITarefaDAO;
    begin
      LDAO := TDAOFactory.CreateTarefaDAO;
      AJSONObject.AddPair('total', TJSONNumber.Create(LDAO.ObterTotalTarefas));
    end
  );
end;

class procedure TEstatisticaController.GetMediaPrioridade(Req: THorseRequest; Res: THorseResponse; Next: TProc);
begin
  TController.SendJSONObject(Res,
    procedure(AJSONObject: TJSONObject)
    var
      LDAO: ITarefaDAO;
    begin
      LDAO := TDAOFactory.CreateTarefaDAO;
      AJSONObject.AddPair('media_prioridade', TJSONNumber.Create(LDAO.ObterMediaPrioridadePendentes));
    end
  );
end;

class procedure TEstatisticaController.GetConcluidasUltimos7Dias(Req: THorseRequest; Res: THorseResponse; Next: TProc);
begin
  TController.SendJSONObject(Res,
    procedure(AJSONObject: TJSONObject)
    var
      LDAO: ITarefaDAO;
    begin
      LDAO := TDAOFactory.CreateTarefaDAO;
      AJSONObject.AddPair('concluidas_7dias', TJSONNumber.Create(LDAO.ObterTotalConcluidasUltimos7Dias));
    end
  );
end;

end.
