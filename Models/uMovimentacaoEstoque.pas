unit uMovimentacaoEstoque;

interface

uses
  System.SysUtils;

type
  TMovimentacaoEstoque = class
  private
    FID: Integer;
    FProdutoID: Integer;
    FCodigoPortal: Integer;
    FDescricaoProduto: string;
    FDataHora: TDateTime;
    FTipo: string;
    FQuantidade: Integer;
    FMotivo: string;
    FFisicoAnterior: Integer;
    FFisicoPosterior: Integer;
  public
    property ID: Integer read FID write FID;
    property ProdutoID: Integer read FProdutoID write FProdutoID;
    property CodigoPortal: Integer read FCodigoPortal write FCodigoPortal;
    property DescricaoProduto: string read FDescricaoProduto write FDescricaoProduto;
    property DataHora: TDateTime read FDataHora write FDataHora;
    property Tipo: string read FTipo write FTipo;
    property Quantidade: Integer read FQuantidade write FQuantidade;
    property Motivo: string read FMotivo write FMotivo;
    property FisicoAnterior: Integer read FFisicoAnterior write FFisicoAnterior;
    property FisicoPosterior: Integer read FFisicoPosterior write FFisicoPosterior;
  end;

implementation

end.
