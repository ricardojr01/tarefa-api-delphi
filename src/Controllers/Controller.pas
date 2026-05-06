unit Controller;

interface

uses
  System.JSON,
  System.SysUtils,
  Horse;

type
  // Exceção customizada para ser tratada pelo Controller
  EControllerException = class(Exception)
  private
    FStatus: THTTPStatus;
  public
    constructor Create(AStatus: THTTPStatus; const AMessage: string);
    property Status: THTTPStatus read FStatus;
  end;

  // Assinaturas para os métodos anônimos (Closures) que vamos injetar
  TActionJSONArray = reference to procedure(AJSONArray: TJSONArray);
  TActionJSONObject = reference to procedure(AJSONObject: TJSONObject);
  TActionExecute = reference to procedure;

  TController = class
  public
    { Abstrai o ciclo de vida de um TJSONArray e o envio da resposta }
    class procedure SendJSONArray(Res: THorseResponse; Action: TActionJSONArray);
    
    { Abstrai o ciclo de vida de um TJSONObject e o envio da resposta }
    class procedure SendJSONObject(Res: THorseResponse; Action: TActionJSONObject);

    { Abstrai rotinas customizadas gerenciando try..except para o Horse }
    class procedure Execute(Res: THorseResponse; Action: TActionExecute);
  end;

implementation

{ EControllerException }

constructor EControllerException.Create(AStatus: THTTPStatus; const AMessage: string);
begin
  inherited Create(AMessage);
  FStatus := AStatus;
end;

{ TController }

class procedure TController.SendJSONArray(Res: THorseResponse; Action: TActionJSONArray);
var
  LJSONArray: TJSONArray;
begin
  LJSONArray := TJSONArray.Create;
  try
    // Executa a regra de negócio que vai preencher o Array (injetada via parâmetro)
    Action(LJSONArray);
    
    // Envia a resposta via Jhonson, que passará a gerenciar a memória do objeto
    Res.Send<TJSONArray>(LJSONArray);
  except
    on E: EControllerException do
    begin
      LJSONArray.Free;
      Res.Status(E.Status).Send(E.Message);
    end;
    on E: Exception do
    begin
      LJSONArray.Free;
      Res.Status(THTTPStatus.InternalServerError).Send('Erro interno: ' + E.Message);
    end;
  end;
end;

class procedure TController.SendJSONObject(Res: THorseResponse; Action: TActionJSONObject);
var
  LJSONObject: TJSONObject;
begin
  LJSONObject := TJSONObject.Create;
  try
    // Executa a regra de negócio
    Action(LJSONObject);
    
    Res.Send<TJSONObject>(LJSONObject);
  except
    on E: EControllerException do
    begin
      LJSONObject.Free;
      Res.Status(E.Status).Send(E.Message);
    end;
    on E: Exception do
    begin
      LJSONObject.Free;
      Res.Status(THTTPStatus.InternalServerError).Send('Erro interno: ' + E.Message);
    end;
  end;
end;

class procedure TController.Execute(Res: THorseResponse; Action: TActionExecute);
begin
  try
    Action();
  except
    on E: EControllerException do
      Res.Status(E.Status).Send(E.Message);
    on E: Exception do
      Res.Status(THTTPStatus.InternalServerError).Send('Erro interno: ' + E.Message);
  end;
end;

end.
