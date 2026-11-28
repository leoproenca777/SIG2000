unit uImportacaoTentativa;

interface

uses
  System.SysUtils;

type
  TImportacaoTentativa = class
  private
    FID: Integer;
    FCodigoPedidoPortal: Integer;
    FInicio: TDateTime;
    FFim: TDateTime;
    FStatus: string;
    FMensagem: string;
    FTentativaOrigemID: Integer;
  public
    property ID: Integer read FID write FID;
    property CodigoPedidoPortal: Integer read FCodigoPedidoPortal write FCodigoPedidoPortal;
    property Inicio: TDateTime read FInicio write FInicio;
    property Fim: TDateTime read FFim write FFim;
    property Status: string read FStatus write FStatus;
    property Mensagem: string read FMensagem write FMensagem;
    property TentativaOrigemID: Integer read FTentativaOrigemID write FTentativaOrigemID;
  end;

implementation

end.
