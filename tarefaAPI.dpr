program tarefaAPI;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  Winapi.ActiveX,
  Horse,
  Horse.Cors,
  Horse.Jhonson,
  Horse.BasicAuthentication,
  TarefaController in 'src\controllers\TarefaController.pas',
  EstatisticaController in 'src\controllers\EstatisticaController.pas',
  Interfaces in 'src\model\interfaces\Interfaces.pas',
  DBConnection in 'src\infra\DBConnection.pas',
  Tarefa in 'src\model\entities\Tarefa.pas',
  TarefaDAO in 'src\model\dao\TarefaDAO.pas',
  Factory in 'src\model\factories\Factory.pas',
  DAO in 'src\model\dao\DAO.pas',
  Controller in 'src\Controllers\Controller.pas';

procedure OnListen;
begin
  Writeln(Format('Servidor rodando na porta %d...',[THorse.Port]));
end;

function AuthCallback(const AUsername, APassword: string): boolean;
begin
  // Autenticação simples (em um sistema real, validaria no DB)
  result := (AUsername = 'admin') and (APassword = 'admin123');
end;

begin
  ReportMemoryLeaksOnShutdown := True;
  
  // Necessário para inicializar COM e usar ADO em Console Apps
  CoInitialize(nil);

  try
    // Permite que navegadores de origens diferentes acessem a API
    THorse.Use(Cors);

    // Converte automaticamente Objetos/Arrays para JSON e vice-versa
    THorse.Use(Jhonson);

    // Configuração do Basic Auth
    THorse.Use(HorseBasicAuthentication(AuthCallback));

    THorse.Get('/ping',
      procedure(Req: THorseRequest; Res: THorseResponse; Next: TProc)
      begin
        Res.Send('Service: OK!');
      end);

    // Registro das rotas dos Controllers
    TTarefaController.RegisterRoutes;
    TEstatisticaController.RegisterRoutes;

    THorse.Listen(9000, OnListen);
  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
  
  CoUninitialize;
end.
