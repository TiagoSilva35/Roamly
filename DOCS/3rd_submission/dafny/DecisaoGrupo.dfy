// =====================================================================================================
// F2. Decisão do grupo (UC-04: «Levar o grupo a decidir sobre a proposta»)
// Roamly · Entrega 3 · Responsável: Tiago (T2) · Revisor: José
//
// Gerado com IA seguindo o tutorial «From BDD to Dafny» (RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf,
// nesta pasta) e as regras de AGENTS.md. Verificar com ./verify.sh (Dafny 4.11.0).
// Fontes: UC-04 em ../../2nd_submission/casos_de_uso/corrigidos/ e a funcionalidade BDD abaixo.
// =====================================================================================================
//
// -----------------------------------------------------------------------------------------------------
// 1. A FUNCIONALIDADE (texto integral de ../../2nd_submission/bdd/UC-04-decide-with-the-group.feature)
// -----------------------------------------------------------------------------------------------------
//
// # language: pt
// @UC-04
// Funcionalidade: Levar o grupo a decidir sobre a proposta
//   Como organizador(a) do grupo
//   Quero que cada membro diga em que datas pode ir e se aceita cada item da proposta
//   Para registar o que o grupo combinou antes de o preço mudar
//
//   Contexto:
//     Dado que a proposta da viagem tem um total de 294 € por pessoa, dentro do limite de 300 € por pessoa
//     E o grupo tem o organizador, o Amigo A e o Amigo B
//
//   @passo-principal @US-14 @US-15 @US-16 @US-31 @US-18
//   Cenário: Todos podem ir nas datas propostas e aceitam todos os itens
//     Dado que o organizador partilhou a proposta com o grupo
//     E o Amigo A e o Amigo B podem ir nas datas propostas
//     E o Amigo A e o Amigo B aceitam todos os itens
//     Quando o organizador regista na proposta o que o grupo combinou
//     Então todos os membros veem a decisão junto dos itens a que se refere
//     E o organizador vê que todos responderam e que não há itens em divergência
//
//   @passo-principal @US-14 @US-10
//   Cenário: A proposta partilhada mostra o que foi cortado
//     Dado que o organizador cortou a visita à mina de sal da proposta
//     Quando o organizador partilha a proposta com o grupo
//     Então cada membro vê os itens, os preços e o total de 294 € por pessoa
//     E cada membro vê que a visita à mina de sal foi cortada e porquê
//
//   @ext-2a @US-14 @FM.9 @SM.21 @AM.25
//   Cenário: Um membro não abre a proposta partilhada
//     Dado que o organizador partilhou a proposta com o grupo
//     E o Amigo A não abriu a proposta
//     Quando o organizador envia ao Amigo A um resumo da proposta
//     Então o Amigo A recebe um resumo com o total de 294 € por pessoa, que se lê na própria conversa do grupo
//     E o organizador continua a ver o Amigo A entre quem ainda não respondeu
//
//   @ext-3a @US-15 @US-31
//   Cenário: Um membro não pode ir nas datas propostas
//     Dado que o organizador partilhou a proposta com o grupo
//     E a proposta é para as datas de 6 a 10 de março
//     Quando o Amigo B indica que não pode nessas datas, mas pode de 13 a 17 de março
//     Então o organizador vê, junto da resposta do Amigo B, que ele pode de 13 a 17 de março
//     E as datas da proposta continuam a ser de 6 a 10 de março até o organizador decidir refazer a pesquisa
//
//   @ext-4a @US-16
//   Cenário: Um membro não aceita um item
//     Dado que o organizador partilhou a proposta com o grupo
//     Quando o Amigo A indica que não aceita o alojamento: «dormitório não»
//     Então todos os membros veem a resposta do Amigo A junto do alojamento
//     E o organizador vê que há divergência no alojamento
//
//   @ext-5a @US-31 @FM.8
//   Cenário: Os membros demoram a responder
//     Dado que o organizador partilhou a proposta com o grupo há dois dias
//     E o Amigo A já indicou as suas datas e a sua opinião sobre cada item
//     E o Amigo B ainda não respondeu
//     Quando o organizador consulta as respostas do grupo
//     Então o organizador vê que falta a resposta do Amigo B
//     E as datas e as opiniões do Amigo A continuam guardadas
//
//   @ext-6a @US-18 @SM.22 @PM.29
//   Cenário: O grupo decide ao vivo, à volta de um só telemóvel
//     Dado que o organizador partilhou a proposta com o grupo
//     E o grupo combinou as atividades no café, à volta de um só telemóvel
//     Quando o organizador regista na proposta o que o grupo combinou
//     Então todos os membros veem a decisão junto dos itens a que se refere
//
//   @ext-*b @US-08 @FM.2 @SM.17
//   Cenário: O preço de um voo sobe enquanto o grupo decide
//     Dado que o organizador partilhou a proposta com o grupo
//     E o Amigo B ainda não respondeu
//     Quando o preço do voo sobe 19 € por pessoa
//     Então o organizador e os membros são avisados de que o voo subiu 19 € por pessoa
//     E o aviso diz só de quanto subiu, sem mensagens de urgência
//     E todos os membros veem na proposta o novo total de 313 € por pessoa
//
// -----------------------------------------------------------------------------------------------------
// 2. MAPA: CADA PASSO GIVEN/WHEN/THEN -> ELEMENTO DAFNY QUE O REALIZA
//    (passos com a mesma redação em vários cenários aparecem uma só vez, como no BDD)
// -----------------------------------------------------------------------------------------------------
//
// Passo BDD                                                        | Elemento Dafny
// -----------------------------------------------------------------|----------------------------------------------
// Contexto: total de 294 € por pessoa, dentro do limite de 300 €   | Contexto(): TotalPorPessoa() == 29400 <= LIMITE
// Contexto: o grupo tem o organizador, o Amigo A e o Amigo B       | Contexto(): membros == {ORG, AMIGO_A, AMIGO_B}
// Dado que o organizador partilhou a proposta com o grupo          | Partilhar(): ensures partilhada
// E o Amigo A e o Amigo B podem ir nas datas propostas             | IndicarDisponibilidade(m, PodeNasDatas)
// E o Amigo A e o Amigo B aceitam todos os itens                   | IndicarOpiniao(m, i, true) p/ cada i ativo; Aceita(m)
// Quando o organizador regista ... o que o grupo combinou          | RegistarDecisao(ORG, texto, itens): ok ==> decisao == Some(..versao..)
// Então todos os membros veem a decisão junto dos itens            | Vista(m).decisao para todo o m em membros; lema MesmaVista
// E o organizador vê que todos responderam e ... sem divergência   | Faltam() == {} && Divergencias() == {}
// Dado que o organizador cortou a visita à mina de sal             | CortarItem(i, motivo): o item fica, marcado como cortado
// Quando o organizador partilha a proposta com o grupo             | Partilhar()
// Então cada membro vê os itens, os preços e o total de 294 €      | Vista(m).itens, Vista(m).totalPorPessoa == TotalPorPessoa()
// E cada membro vê que a visita à mina de sal foi cortada e porquê | Vista(m).itens[I_MINA].cortado, .motivoCorte
// E o Amigo A não abriu a proposta                                 | AMIGO_A !in abertaPor (AbrirProposta muda-o)
// Quando o organizador envia ao Amigo A um resumo da proposta      | EnviarResumo(AMIGO_A)
// Então o Amigo A recebe um resumo com o total de 294 € ...        | r == Resumo(AMIGO_A, versao, TotalPorPessoa())
//   «... que se lê na própria conversa do grupo»                   | NÃO MODELADO: é o canal de entrega (ver 9.c)
// E o organizador continua a ver o Amigo A entre quem ... falta    | EnviarResumo: ensures Faltam() == old(Faltam())
// E a proposta é para as datas de 6 a 10 de março                  | const inicioProposto, fimProposto
// Quando o Amigo B indica que não pode ..., mas pode de 13 a 17    | IndicarDisponibilidade(AMIGO_B, OutrasDatas(13, 17))
// Então o organizador vê, junto da resposta do Amigo B, 13 a 17    | disponibilidades[AMIGO_B] == OutrasDatas(13, 17)
// E as datas da proposta continuam a ser de 6 a 10 de março ...    | inicioProposto/fimProposto são const: nenhum método as muda
// Quando o Amigo A indica que não aceita o alojamento              | IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, false)
// Então todos os membros veem a resposta do Amigo A junto do aloj. | OpinioesSobre(I_ALOJAMENTO)[AMIGO_A] == false (igual p/ todos)
// E o organizador vê que há divergência no alojamento              | I_ALOJAMENTO in Divergencias()
// Dado que ... partilhou a proposta com o grupo há dois dias       | «há dois dias»: NÃO MODELADO (o tempo fica fora, ver 9.c)
// E o Amigo A já indicou as suas datas e a sua opinião ... item    | Respondeu(AMIGO_A)
// E o Amigo B ainda não respondeu                                  | !Respondeu(AMIGO_B)
// Quando o organizador consulta as respostas do grupo              | Faltam(): função, não muda o estado
// Então o organizador vê que falta a resposta do Amigo B           | Faltam() == {AMIGO_B}
// E as datas e as opiniões do Amigo A continuam guardadas          | disponibilidades[AMIGO_A], opinioes[AMIGO_A] inalterados
// E o grupo combinou as atividades no café, ... um só telemóvel    | NÃO MODELADO: acontece fora do sistema (ver 9.c)
// Quando o preço do voo sobe 19 € por pessoa                       | SubirPreco(I_VOO, preco + 1900)
// Então o organizador e os membros são avisados ... subiu 19 €     | avisos == old(avisos) + [SubidaDePreco(I_VOO, 1900)]; Vista(m).avisos
// E o aviso diz só de quanto subiu, sem mensagens de urgência      | datatype Aviso só tem item e subida: não há campo para texto
// E todos os membros veem na proposta o novo total de 313 €        | SubirPreco: TotalPorPessoa() == old(TotalPorPessoa()) + subida
//
// -----------------------------------------------------------------------------------------------------
// 3. REQUISITOS DA TAREFA T2 (TODO.md, relatório §3.2) -> ELEMENTO DAFNY
// -----------------------------------------------------------------------------------------------------
// (i)   só membros do grupo têm respostas; cada resposta refere-se a uma versão  | Valid(), conjuntos (3) a (5)
// (ii)  «quem falta» = membros sem resposta à versão atual (5, 5a)               | Faltam(), Respondeu()
// (iii) alterar um item ou subir um preço cria nova versão; respostas antigas    | AlterarItem, SubirPreco:
//       deixam de contar como aceitação (*a, *b)                                 |   versao + 1, Faltam() == Respondentes()
// (iv)  itens com divergência = os que algum membro não aceita (4a)              | Divergencias()
// (v)   só o organizador regista a decisão, ligada à versão atual, mesmo com     | RegistarDecisao: ok <==> ... quem == organizador;
//       membros em falta (6, 6b)                                                 |   sem requisito sobre Faltam()
// Garantia mínima: todos os membros veem a mesma versão, atual                   | Vista(m) e lema MesmaVista
// Garantia mínima: as datas e as opiniões já dadas ficam guardadas               | nenhum método apaga entradas de
//                                                                                |   disponibilidades/opinioes (ver ensures)
//
// -----------------------------------------------------------------------------------------------------
// 4. INTERAÇÃO ENTRE CENÁRIOS
// -----------------------------------------------------------------------------------------------------
// - Todos os cenários partilham o mesmo estado: uma só Proposta (restrição técnica do tutorial: um modelo de dados
//   central). Os cenários 3a, 4a e 5a escrevem nas respostas; 2 e *b mudam os itens; 1, 6a e 6b escrevem a decisão.
//   Todos têm de preservar Valid().
// - Sem ordem fixa: os passos 3 (datas) e 4 (opinião) são feitos «por cada membro, no seu tempo». Os membros podem
//   responder em qualquer ordem e cada um pode dar as datas antes ou depois das opiniões. CenarioOrdemDasRespostas
//   executa as ordens possíveis e verifica que dão o mesmo Faltam() e as mesmas Divergencias().
// - Conflito *b vs 3/4: a subida de preço cria uma nova versão, e uma aceitação dada antes deixa de contar. O
//   resultado depende da ordem; CenarioOrdemRespostaESubida verifica as duas. O invariante resolve-o assim: as
//   respostas antigas ficam guardadas (Valid (4): versao <= versao atual), só deixam de contar em Respondeu().
// - Conflito *b vs 6: uma decisão registada antes de uma subida fica ligada à versão antiga. DecisaoAtual() diz se a
//   decisão é da versão que todos veem; a decisão antiga não é apagada.
//
// Convenções: valores em cêntimos (nat); datas em dias (nat) contados a partir de 28 de fevereiro, para que o dia N
// seja «N de março» nos exemplos (6 de março = 6). Nomes do glossário da Entrega 2 (Proposta, Membro, Organizador,
// Opinião, Disponibilidade, Decisão, Alerta de preço, Total por pessoa).
// =====================================================================================================

module DecisaoGrupo {

  // ---------------------------------------------------------------------------------------------------
  // Tipos do domínio
  // ---------------------------------------------------------------------------------------------------

  // Identifica um membro do grupo (glossário: «Membro»). Uma string chega: o modelo só compara identidades.
  type MembroId = string

  // Dinheiro em cêntimos. `nat` porque nenhum preço é negativo e evita arredondamentos de `real`.
  type Cents = nat

  // Data como número de dias desde a data de referência (ver convenções no cabeçalho).
  type Dia = nat

  // Valor opcional (a decisão ainda pode não existir). Dafny não traz um Option de série.
  datatype Option<T> = None | Some(value: T)

  // Os três tipos de Opção do glossário. Só serve para leitura; nenhuma regra depende do tipo.
  datatype TipoItem = Voo | Alojamento | Atividade

  // Um item da proposta (glossário: «Opção»). Cortar não apaga: o item fica «riscado mas visível» (US-10), por isso
  // `cortado` e `motivoCorte` são campos do item e não uma remoção da lista.
  datatype Item = Item(nome: string, tipo: TipoItem, precoPorPessoa: Cents, cortado: bool, motivoCorte: string)

  // Glossário «Disponibilidade»: pode nas datas propostas, ou em que outras datas pode (passo 3, 3a).
  datatype Disponibilidade = PodeNasDatas | OutrasDatas(inicio: Dia, fim: Dia)

  // As opiniões de um membro (glossário «Opinião»): para cada item (índice em `itens`), true = aceita,
  // false = não aceita. `versao` é a versão da proposta a que o membro respondeu; é isto que permite dizer que uma
  // aceitação dada a uma versão antiga deixa de contar (*a, *b).
  datatype Opinioes = Opinioes(versao: nat, porItem: map<nat, bool>)

  // Glossário «Decisão»: o que o grupo combinou, junto dos itens a que se refere (passo 7), ligado à versão da
  // proposta em que foi registada (requisito (v)).
  datatype Decisao = Decisao(versao: nat, texto: string, itens: set<nat>)

  // Glossário «Alerta de preço» (*b, US-08). O tipo só tem o item e o valor da subida: não há campo de texto livre,
  // por isso nenhum aviso pode levar uma mensagem de urgência («o aviso diz só de quanto subiu»). É uma garantia de
  // estrutura, não de comportamento.
  datatype Aviso = SubidaDePreco(item: nat, subida: Cents)

  // O resumo que o organizador manda a quem não abre a proposta (2a): para quem, de que versão e o total por pessoa.
  datatype Resumo = Resumo(membro: MembroId, versao: nat, totalPorPessoa: Cents)

  // O que um membro vê ao abrir a proposta (passo 2 e passo 7). Não inclui nada que dependa de quem vê.
  datatype Vista = Vista(versao: nat, itens: seq<Item>, totalPorPessoa: Cents, inicio: Dia, fim: Dia,
                         decisao: Option<Decisao>, avisos: seq<Aviso>)

  // ---------------------------------------------------------------------------------------------------
  // Regras de negócio com nome (usadas pela especificação e pela implementação, para não divergirem)
  // ---------------------------------------------------------------------------------------------------

  // Datas alternativas só fazem sentido como intervalo (início <= fim). PodeNasDatas é sempre válida.
  predicate DisponibilidadeValida(d: Disponibilidade)
  {
    d.OutrasDatas? ==> d.inicio <= d.fim
  }

  // Quanto um item soma ao total por pessoa: o preço, ou 0 se foi cortado (US-10: cortar tira o valor do total,
  // mas não tira o item da proposta).
  function ValorNoTotal(it: Item): Cents
  {
    if it.cortado then 0 else it.precoPorPessoa
  }

  // Total por pessoa (glossário): soma do valor de todos os itens não cortados. Definido a partir do fim da
  // sequência porque é assim que o ciclo de CalcularTotal() a percorre (prefixos crescentes).
  // Nota: o glossário soma também o transporte até ao aeroporto; isso é da F1 (TotalPorPessoa.dfy), aqui fica fora.
  function Soma(s: seq<Item>): Cents
    decreases |s|
  {
    if |s| == 0 then 0 else Soma(s[..|s|-1]) + ValorNoTotal(s[|s|-1])
  }

  // Lema: trocar o item i muda a soma exatamente pela diferença entre o valor novo e o antigo. Escrito com somas dos
  // dois lados para não haver subtração de `nat`. O verificador precisa dele (indução na sequência) para provar o
  // «novo total de 313 €» de *b e o total depois de cortar.
  lemma SomaComItemTrocado(s: seq<Item>, i: nat, novo: Item)
    requires i < |s|
    ensures Soma(s[i := novo]) + ValorNoTotal(s[i]) == Soma(s) + ValorNoTotal(novo)
    decreases |s|
  {
    if i == |s| - 1 {
      // O item trocado é o último: o prefixo é o mesmo nas duas sequências.
      assert s[i := novo][..|s|-1] == s[..|s|-1];
    } else {
      // O item trocado está no prefixo: aplicar o lema ao prefixo (hipótese de indução).
      assert s[i := novo][..|s|-1] == s[..|s|-1][i := novo];
      SomaComItemTrocado(s[..|s|-1], i, novo);
    }
  }

  // Lema: a soma de uma proposta com 4 itens, desdobrada. O verificador não desdobra Soma (recursiva) quatro níveis
  // por si; sem isto não prova o total de 294 € do Contexto.
  lemma SomaDeQuatro(s: seq<Item>)
    requires |s| == 4
    ensures Soma(s) == ValorNoTotal(s[0]) + ValorNoTotal(s[1]) + ValorNoTotal(s[2]) + ValorNoTotal(s[3])
  {
    // Desdobrar a definição de Soma uma vez por item, do fim para o princípio.
    assert s[..3][..2] == s[..2] && s[..2][..1] == s[..1] && s[..1][..0] == [];
    calc {
      Soma(s);
      Soma(s[..3]) + ValorNoTotal(s[3]);
      Soma(s[..2]) + ValorNoTotal(s[2]) + ValorNoTotal(s[3]);
      Soma(s[..1]) + ValorNoTotal(s[1]) + ValorNoTotal(s[2]) + ValorNoTotal(s[3]);
      ValorNoTotal(s[0]) + ValorNoTotal(s[1]) + ValorNoTotal(s[2]) + ValorNoTotal(s[3]);
    }
  }

  // ---------------------------------------------------------------------------------------------------
  // O estado: uma só classe com a proposta, o grupo, as respostas e a decisão
  // ---------------------------------------------------------------------------------------------------

  class Proposta {

    // O grupo e as datas da proposta são `const`: durante a decisão o grupo é fixo («o organizador sabe quem vai»,
    // pré-condição do UC-04) e as datas só mudam se o organizador refizer a pesquisa (UC-01 *a), o que cria outra
    // proposta. Ser `const` é o que garante «as datas da proposta continuam a ser de 6 a 10 de março» (3a).
    const organizador: MembroId
    const membros: set<MembroId>
    const inicioProposto: Dia
    const fimProposto: Dia

    // Os itens da proposta, por índice. Nunca se removem itens (cortar só os marca), por isso um índice válido
    // continua válido e as opiniões guardadas nunca ficam a apontar para um item que já não existe.
    var itens: seq<Item>

    // Versão da proposta. Cada alteração de item ou subida de preço soma 1 (*a, *b).
    var versao: nat

    // Passo 1 já aconteceu?
    var partilhada: bool

    // Membros que já abriram a proposta partilhada (2a: «o Amigo A não abriu a proposta»).
    var abertaPor: set<MembroId>

    // Passo 3 de cada membro. Não depende da versão: as datas em que alguém pode ir não mudam por um preço subir.
    var disponibilidades: map<MembroId, Disponibilidade>

    // Passo 4 de cada membro, com a versão a que respondeu.
    var opinioes: map<MembroId, Opinioes>

    // Passo 6/7: a decisão registada, se já houver.
    var decisao: Option<Decisao>

    // Avisos de subida de preço (*b), por ordem. Todos os membros os veem (fazem parte da Vista).
    var avisos: seq<Aviso>

    // Resumos enviados a quem não abriu a proposta (2a), por ordem.
    var resumos: seq<Resumo>

    // Quem tem de responder: os membros do grupo, menos o organizador (os «membros» são o ator secundário do UC-04;
    // o organizador regista, não responde). Ver pressuposto 9.a.
    function Respondentes(): set<MembroId>
    {
      membros - {organizador}
    }

    // -------------------------------------------------------------------------------------------------
    // Invariante de classe. Todos os métodos o assumem (requires) e o restabelecem (ensures).
    // -------------------------------------------------------------------------------------------------
    ghost predicate Valid()
      reads this
    {
      // (1) O grupo tem exatamente um organizador, e ele é membro do grupo (glossário «Grupo»).
      organizador in membros
      // (2) As datas da proposta formam um intervalo.
      && inicioProposto <= fimProposto
      // (3) Só quem tem de responder tem respostas: nem pessoas de fora do grupo, nem o organizador. [requisito (i)]
      && disponibilidades.Keys <= Respondentes()
      && opinioes.Keys <= Respondentes()
      // (4) Cada resposta refere-se a uma versão que existiu: a atual ou uma anterior. [requisito (i)]
      && (forall m :: m in opinioes ==> opinioes[m].versao <= versao)
      // (5) As opiniões são sobre itens que existem na proposta.
      && (forall m :: m in opinioes ==> forall i :: i in opinioes[m].porItem ==> i < |itens|)
      // (6) Datas alternativas guardadas são intervalos válidos.
      && (forall m :: m in disponibilidades ==> DisponibilidadeValida(disponibilidades[m]))
      // (7) Antes de a proposta ser partilhada (passo 1) ninguém a abriu, respondeu ou recebeu resumo, e não há decisão.
      && (!partilhada ==> abertaPor == {} && disponibilidades == map[] && opinioes == map[]
                          && decisao.None? && resumos == [])
      // (8) Quem abriu a proposta é do grupo.
      && abertaPor <= membros
      // (9) A decisão refere-se a uma versão que existiu e a itens que existem.
      && (decisao.Some? ==> decisao.value.versao <= versao
                            && forall i :: i in decisao.value.itens ==> i < |itens|)
      // (10) Cada aviso refere-se a um item que existe.
      && (forall k :: 0 <= k < |avisos| ==> avisos[k].item < |itens|)
    }

    // -------------------------------------------------------------------------------------------------
    // Funções de leitura (o que se mostra). São compiladas: a especificação e a implementação usam as mesmas.
    // -------------------------------------------------------------------------------------------------

    // Total por pessoa da versão atual.
    function TotalPorPessoa(): Cents
      reads this
    {
      Soma(itens)
    }

    // Índices dos itens que contam (não cortados). É sobre estes que cada membro tem de dar opinião.
    function ItensAtivos(): set<nat>
      reads this
    {
      set i: nat | i < |itens| && !itens[i].cortado
    }

    // O membro m deu opiniões à versão atual?
    predicate OpinioesAtuais(m: MembroId)
      reads this
    {
      m in opinioes && opinioes[m].versao == versao
    }

    // Passo 5: m respondeu à versão atual = indicou as datas (passo 3) e deu opinião, nesta versão, sobre todos os
    // itens ativos (passo 4). Uma resposta a uma versão anterior não conta. [requisito (ii), (iii)]
    predicate Respondeu(m: MembroId)
      reads this
    {
      m in disponibilidades && OpinioesAtuais(m) && ItensAtivos() <= opinioes[m].porItem.Keys
    }

    // m aceita a versão atual: respondeu e aceita todos os itens ativos.
    predicate Aceita(m: MembroId)
      reads this
    {
      Respondeu(m) && forall i :: i in ItensAtivos() ==> opinioes[m].porItem[i]
    }

    // Passo 5, 5a: «quem ainda falta» é exatamente quem tem de responder e não respondeu à versão atual. [requisito (ii)]
    function Faltam(): set<MembroId>
      reads this
    {
      set m | m in Respondentes() && !Respondeu(m)
    }

    // 4a: o membro m, na versão atual, diz que não aceita o item i.
    predicate Rejeita(m: MembroId, i: nat)
      reads this
    {
      OpinioesAtuais(m) && i in opinioes[m].porItem && !opinioes[m].porItem[i]
    }

    // Passo 5, 4a: itens em que o grupo diverge = os que algum membro, na versão atual, diz que não aceita.
    // [requisito (iv)]
    function Divergencias(): set<nat>
      reads this
    {
      set m, i | m in opinioes.Keys && i in opinioes[m].porItem.Keys && Rejeita(m, i) :: i
    }

    // Requisito (iv) dito por palavras: um item está em divergência se e só se algum membro, na versão atual, não o
    // aceita. O verificador precisa de o ver escrito assim para usar o membro como testemunha (cenário 4a).
    lemma DivergenciaSeAlguemRejeita(i: nat)
      ensures i in Divergencias() <==> exists m :: m in opinioes && Rejeita(m, i)
    {
      if exists m :: m in opinioes && Rejeita(m, i) {
        var m :| m in opinioes && Rejeita(m, i);
        assert i in opinioes[m].porItem.Keys;
      }
    }

    // Se nenhuma opinião atual é «não aceito», não há divergências (usado no passo principal).
    lemma SemRejeicoesSemDivergencias()
      requires forall m, i :: !Rejeita(m, i)
      ensures Divergencias() == {}
    {
    }

    // 4a: as opiniões sobre o item i (versão atual), por membro. Não recebe quem vê: todos veem o mesmo.
    function OpinioesSobre(i: nat): map<MembroId, bool>
      reads this
    {
      map m | m in opinioes.Keys && OpinioesAtuais(m) && i in opinioes[m].porItem :: opinioes[m].porItem[i]
    }

    // A decisão registada é da versão que todos veem agora? (Conflito *b vs 6, ver cabeçalho §4.)
    predicate DecisaoAtual()
      reads this
    {
      decisao.Some? && decisao.value.versao == versao
    }

    // Passos 2 e 7: o que o membro m vê. O resultado não depende de m: é a garantia mínima «todos os membros veem
    // a mesma versão, atual, da proposta» (provada no lema MesmaVista). Com um modelo de dados central (restrição
    // técnica do tutorial) isto é verdade por construção; o lema torna-o explícito.
    function VistaDe(m: MembroId): Vista
      requires m in membros
      reads this
    {
      Vista(versao, itens, TotalPorPessoa(), inicioProposto, fimProposto, decisao, avisos)
    }

    // Garantia mínima: dois membros quaisquer veem a mesma proposta, e é a versão atual.
    lemma MesmaVista()
      ensures forall a, b :: a in membros && b in membros ==> VistaDe(a) == VistaDe(b)
      ensures forall a :: a in membros ==> VistaDe(a).versao == versao
    {
    }

    // -------------------------------------------------------------------------------------------------
    // Condições de enquadramento com nome (o que cada método NÃO muda)
    // -------------------------------------------------------------------------------------------------

    // Os itens, a versão e o estado de partilha ficam como estavam.
    twostate predicate PropostaInalterada()
      reads this
    {
      itens == old(itens) && versao == old(versao) && partilhada == old(partilhada)
    }

    // As datas e as opiniões dadas ficam como estavam.
    twostate predicate RespostasInalteradas()
      reads this
    {
      disponibilidades == old(disponibilidades) && opinioes == old(opinioes)
    }

    // A decisão, os avisos, os resumos e quem abriu ficam como estavam.
    twostate predicate RegistosInalterados()
      reads this
    {
      decisao == old(decisao) && avisos == old(avisos) && resumos == old(resumos) && abertaPor == old(abertaPor)
    }

    // -------------------------------------------------------------------------------------------------
    // Construção (o Contexto do BDD: a proposta existe e o grupo é conhecido)
    // -------------------------------------------------------------------------------------------------

    constructor (org: MembroId, grupo: set<MembroId>, its: seq<Item>, inicio: Dia, fim: Dia)
      requires org in grupo        // o organizador é membro do grupo
      requires inicio <= fim       // as datas da proposta formam um intervalo
      ensures Valid()
      ensures organizador == org && membros == grupo && inicioProposto == inicio && fimProposto == fim
      ensures itens == its && versao == 0 && !partilhada
      ensures abertaPor == {} && disponibilidades == map[] && opinioes == map[]
      ensures decisao == None && avisos == [] && resumos == []
    {
      organizador := org;
      membros := grupo;
      inicioProposto := inicio;
      fimProposto := fim;
      itens := its;
      versao := 0;
      partilhada := false;
      abertaPor := {};
      disponibilidades := map[];
      opinioes := map[];
      decisao := None;
      avisos := [];
      resumos := [];
    }

    // -------------------------------------------------------------------------------------------------
    // Passo 1: «o organizador partilha a proposta com o grupo»
    // -------------------------------------------------------------------------------------------------
    method Partilhar()
      requires Valid()
      modifies this
      ensures Valid()
      ensures partilhada
      // Partilhar não muda o que se partilha: itens, versão e total ficam iguais.
      ensures itens == old(itens) && versao == old(versao)
      ensures RespostasInalteradas() && RegistosInalterados()
    {
      partilhada := true;
    }

    // 2a: um membro abre a proposta. Abrir não é responder: quem falta continua igual.
    method AbrirProposta(m: MembroId)
      requires Valid() && partilhada && m in membros
      modifies this
      ensures Valid()
      ensures abertaPor == old(abertaPor) + {m}
      ensures PropostaInalterada() && RespostasInalteradas()
      ensures decisao == old(decisao) && avisos == old(avisos) && resumos == old(resumos)
      ensures Faltam() == old(Faltam())
    {
      abertaPor := abertaPor + {m};
    }

    // -------------------------------------------------------------------------------------------------
    // 2a: «o organizador envia ao Amigo A um resumo da proposta»
    // -------------------------------------------------------------------------------------------------
    method EnviarResumo(m: MembroId) returns (r: Resumo)
      requires Valid() && partilhada && m in Respondentes()
      modifies this
      ensures Valid()
      // «o Amigo A recebe um resumo com o total de 294 € por pessoa»: o resumo leva o total da versão atual.
      ensures r == Resumo(m, versao, TotalPorPessoa())
      ensures resumos == old(resumos) + [r]
      // «o organizador continua a ver o Amigo A entre quem ainda não respondeu»: mandar um resumo não é responder.
      ensures Faltam() == old(Faltam())
      ensures PropostaInalterada() && RespostasInalteradas()
      ensures decisao == old(decisao) && avisos == old(avisos) && abertaPor == old(abertaPor)
    {
      var total := CalcularTotal();
      r := Resumo(m, versao, total);
      resumos := resumos + [r];
    }

    // -------------------------------------------------------------------------------------------------
    // Passo 3, 3a: «o Amigo B indica que não pode nessas datas, mas pode de 13 a 17 de março»
    // Devolve ok == false, sem mudar nada, se a regra de negócio não deixar (alguém de fora do grupo, o organizador,
    // proposta ainda não partilhada, ou datas alternativas com início depois do fim).
    // -------------------------------------------------------------------------------------------------
    method IndicarDisponibilidade(m: MembroId, d: Disponibilidade) returns (ok: bool)
      requires Valid()
      modifies this
      ensures Valid()
      ensures ok <==> partilhada && m in Respondentes() && DisponibilidadeValida(d)
      // «o organizador vê, junto da resposta do Amigo B, que ele pode de 13 a 17 de março»
      ensures ok ==> disponibilidades == old(disponibilidades)[m := d]
      ensures !ok ==> disponibilidades == old(disponibilidades)
      // «as datas da proposta continuam a ser de 6 a 10 de março»: a proposta não muda (e as datas são const).
      ensures PropostaInalterada() && opinioes == old(opinioes) && RegistosInalterados()
    {
      if partilhada && m in Respondentes() && DisponibilidadeValida(d) {
        disponibilidades := disponibilidades[m := d];
        ok := true;
      } else {
        ok := false;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // Passo 4, 4a: «o Amigo A indica que não aceita o alojamento»
    // Se m já tinha opiniões desta versão, acrescenta/atualiza a do item i; se só tinha de uma versão anterior,
    // começa uma resposta nova a esta versão (as opiniões antigas já não contavam, ver pressuposto 9.d).
    // -------------------------------------------------------------------------------------------------
    method IndicarOpiniao(m: MembroId, i: nat, aceita: bool) returns (ok: bool)
      requires Valid() && i < |itens|     // o item existe: quem chama escolhe-o da proposta
      modifies this
      ensures Valid()
      ensures ok <==> partilhada && m in Respondentes()
      ensures ok ==> opinioes == old(opinioes)[m := Opinioes(versao,
                                    (if old(OpinioesAtuais(m)) then old(opinioes[m].porItem) else map[])[i := aceita])]
      ensures !ok ==> opinioes == old(opinioes)
      ensures PropostaInalterada() && disponibilidades == old(disponibilidades) && RegistosInalterados()
    {
      if partilhada && m in Respondentes() {
        var anteriores := if m in opinioes && opinioes[m].versao == versao then opinioes[m].porItem else map[];
        opinioes := opinioes[m := Opinioes(versao, anteriores[i := aceita])];
        ok := true;
      } else {
        ok := false;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // Passos 6 e 7, 6a, 6b: «o organizador regista na proposta o que o grupo combinou»
    // -------------------------------------------------------------------------------------------------
    method RegistarDecisao(quem: MembroId, texto: string, refs: set<nat>) returns (ok: bool)
      requires Valid()
      requires forall i :: i in refs ==> i < |itens|   // a decisão refere-se a itens da proposta
      modifies this
      ensures Valid()
      // Só o organizador regista, e só depois de partilhar. Não se exige Faltam() == {}: 6b permite registar com
      // membros em falta. [requisito (v)]
      ensures ok <==> partilhada && quem == organizador
      // A decisão fica ligada à versão atual e aos itens a que se refere (passo 7).
      ensures ok ==> decisao == Some(Decisao(versao, texto, refs)) && DecisaoAtual()
      ensures !ok ==> decisao == old(decisao)
      // Registar não muda as respostas nem quem falta (6b: os membros em falta continuam em falta e também veem a
      // decisão, porque a Vista é a mesma para todos).
      ensures PropostaInalterada() && RespostasInalteradas()
      ensures avisos == old(avisos) && resumos == old(resumos) && abertaPor == old(abertaPor)
      ensures Faltam() == old(Faltam())
    {
      if partilhada && quem == organizador {
        decisao := Some(Decisao(versao, texto, refs));
        ok := true;
      } else {
        ok := false;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // *a: «o organizador altera um item depois de partilhar a proposta»
    // Cria uma versão nova. As respostas ficam guardadas mas deixam de contar. [requisito (iii)]
    // -------------------------------------------------------------------------------------------------
    method AlterarItem(i: nat, novo: Item)
      requires Valid() && i < |itens|
      modifies this
      ensures Valid()
      ensures itens == old(itens)[i := novo]
      ensures versao == old(versao) + 1 && partilhada == old(partilhada)
      // O total muda exatamente pela diferença (escrito sem subtração de nat).
      ensures TotalPorPessoa() + ValorNoTotal(old(itens)[i]) == old(TotalPorPessoa()) + ValorNoTotal(novo)
      // As respostas ficam guardadas (garantia mínima)...
      ensures RespostasInalteradas() && RegistosInalterados()
      // ... mas nenhuma conta para a versão nova: todos voltam a faltar e ninguém aceita.
      ensures Faltam() == Respondentes()
      ensures forall m :: !Aceita(m)
    {
      SomaComItemTrocado(itens, i, novo);
      itens := itens[i := novo];
      versao := versao + 1;
      // Todas as opiniões guardadas têm versão <= versão anterior < versão atual (Valid (4)), logo nenhuma é atual.
      assert forall m :: !OpinioesAtuais(m);
    }

    // Passo principal (cenário 2, US-10): «o organizador cortou a visita à mina de sal». É uma alteração de item
    // (*a): o item continua na proposta, marcado como cortado e com o motivo, e deixa de contar no total.
    method CortarItem(i: nat, motivo: string)
      requires Valid() && i < |itens|
      modifies this
      ensures Valid()
      ensures itens == old(itens)[i := old(itens)[i].(cortado := true, motivoCorte := motivo)]
      ensures |itens| == |old(itens)|        // o item não sai da proposta
      ensures versao == old(versao) + 1 && partilhada == old(partilhada)
      ensures TotalPorPessoa() + ValorNoTotal(old(itens)[i]) == old(TotalPorPessoa())
      ensures RespostasInalteradas() && RegistosInalterados()
      ensures Faltam() == Respondentes()
    {
      AlterarItem(i, itens[i].(cortado := true, motivoCorte := motivo));
    }

    // -------------------------------------------------------------------------------------------------
    // *b: «o preço do voo sobe 19 € por pessoa»
    // -------------------------------------------------------------------------------------------------
    method SubirPreco(i: nat, novoPreco: Cents)
      requires Valid() && i < |itens|
      requires novoPreco > itens[i].precoPorPessoa      // é uma subida (a descida não está no UC-04)
      modifies this
      ensures Valid()
      ensures itens == old(itens)[i := old(itens)[i].(precoPorPessoa := novoPreco)]
      ensures versao == old(versao) + 1 && partilhada == old(partilhada)
      // «o organizador e os membros são avisados de que o voo subiu 19 €»: um aviso, só com o item e a subida.
      ensures avisos == old(avisos) + [SubidaDePreco(i, novoPreco - old(itens)[i].precoPorPessoa)]
      // «todos os membros veem na proposta o novo total de 313 € por pessoa»: o total sobe exatamente a subida
      // (se o item não estiver cortado; um item cortado não conta no total).
      ensures !old(itens)[i].cortado ==>
                TotalPorPessoa() == old(TotalPorPessoa()) + (novoPreco - old(itens)[i].precoPorPessoa)
      ensures old(itens)[i].cortado ==> TotalPorPessoa() == old(TotalPorPessoa())
      // Respostas guardadas, mas a aceitação antiga deixa de contar (*b com *a).
      ensures RespostasInalteradas()
      ensures decisao == old(decisao) && resumos == old(resumos) && abertaPor == old(abertaPor)
      ensures Faltam() == Respondentes()
    {
      var subida := novoPreco - itens[i].precoPorPessoa;
      AlterarItem(i, itens[i].(precoPorPessoa := novoPreco));
      avisos := avisos + [SubidaDePreco(i, subida)];
    }

    // -------------------------------------------------------------------------------------------------
    // Implementação executável do total (usada pelo resumo de 2a). Percorre os itens uma vez.
    // -------------------------------------------------------------------------------------------------
    method CalcularTotal() returns (total: Cents)
      requires Valid()
      ensures total == TotalPorPessoa()
    {
      total := 0;
      var k := 0;
      while k < |itens|
        // O verificador precisa deste invariante: `total` é a soma do prefixo já percorrido.
        invariant 0 <= k <= |itens|
        invariant total == Soma(itens[..k])
      {
        // Sem esta asserção o Dafny não liga Soma(itens[..k+1]) à definição de Soma (que tira o último elemento).
        assert itens[..k+1][..k] == itens[..k];
        total := total + ValorNoTotal(itens[k]);
        k := k + 1;
      }
      assert itens[..|itens|] == itens;
    }
  }

  // =====================================================================================================
  // CENÁRIOS EXECUTÁVEIS: um método por cenário, escrito como Dado/Quando/Então, cada «Então» com um assert.
  // Cada cenário positivo tem ao lado um negativo ou de limite. O Main corre todos.
  // =====================================================================================================

  const ORG: MembroId := "Organizador"
  const AMIGO_A: MembroId := "Amigo A"
  const AMIGO_B: MembroId := "Amigo B"

  // Índices dos itens da proposta de exemplo.
  const I_VOO: nat := 0
  const I_ALOJAMENTO: nat := 1
  const I_ATIVIDADES: nat := 2
  const I_MINA: nat := 3

  // Limite por pessoa do Contexto (300 €). O limite é da F1/F3; aqui só serve para verificar o Contexto.
  const LIMITE: Cents := 30000

  // Motivo do corte da mina de sal. Pressuposto: o BDD diz «e porquê» mas não diz o motivo (ver 9.a).
  const MOTIVO_MINA: string := "o total passava o limite de 300 € por pessoa"

  // Itens de exemplo. Pressuposto: o BDD só fixa o total (294 €); a divisão por itens é ilustrativa (ver 9.a).
  // 120 € + 104 € + 70 € = 294 €; a mina de sal (90 €) é cortada no Contexto.
  const ITENS_INICIAIS: seq<Item> := [
    Item("Voo Porto-Cracóvia", Voo, 12000, false, ""),
    Item("Dormitório no hostel", Alojamento, 10400, false, ""),
    Item("Visita guiada ao centro", Atividade, 7000, false, ""),
    Item("Visita à mina de sal", Atividade, 9000, false, "")
  ]

  // Os itens do Contexto: os iniciais, com a mina de sal cortada.
  const ITENS_CONTEXTO: seq<Item> :=
    ITENS_INICIAIS[I_MINA := ITENS_INICIAIS[I_MINA].(cortado := true, motivoCorte := MOTIVO_MINA)]

  // Contexto: «a proposta da viagem tem um total de 294 € por pessoa, dentro do limite de 300 € por pessoa
  // E o grupo tem o organizador, o Amigo A e o Amigo B». Para o total ser 294 € em todos os cenários, a mina de sal
  // já está cortada no Contexto (é o «Dado» do cenário 2).
  method Contexto() returns (p: Proposta)
    ensures fresh(p) && p.Valid()
    ensures p.organizador == ORG && p.membros == {ORG, AMIGO_A, AMIGO_B}
    ensures p.Respondentes() == {AMIGO_A, AMIGO_B}
    ensures p.inicioProposto == 6 && p.fimProposto == 10
    ensures p.itens == ITENS_CONTEXTO && p.versao == 1
    ensures p.ItensAtivos() == {I_VOO, I_ALOJAMENTO, I_ATIVIDADES}
    ensures p.TotalPorPessoa() == 29400 && p.TotalPorPessoa() <= LIMITE
    ensures !p.partilhada && p.abertaPor == {} && p.disponibilidades == map[] && p.opinioes == map[]
    ensures p.decisao == None && p.avisos == [] && p.resumos == []
  {
    p := new Proposta(ORG, {ORG, AMIGO_A, AMIGO_B}, ITENS_INICIAIS, 6, 10);
    SomaDeQuatro(ITENS_INICIAIS);   // o total antes do corte é 384 €; o CortarItem tira os 90 € da mina
    p.CortarItem(I_MINA, MOTIVO_MINA);
  }

  // «Dado que o organizador partilhou a proposta com o grupo» (repete-se em quase todos os cenários).
  method ContextoPartilhado() returns (p: Proposta)
    ensures fresh(p) && p.Valid() && p.partilhada
    ensures p.organizador == ORG && p.membros == {ORG, AMIGO_A, AMIGO_B}
    ensures p.Respondentes() == {AMIGO_A, AMIGO_B}
    ensures p.inicioProposto == 6 && p.fimProposto == 10
    ensures p.itens == ITENS_CONTEXTO && p.versao == 1
    ensures p.ItensAtivos() == {I_VOO, I_ALOJAMENTO, I_ATIVIDADES}
    ensures p.TotalPorPessoa() == 29400
    ensures p.abertaPor == {} && p.disponibilidades == map[] && p.opinioes == map[]
    ensures p.decisao == None && p.avisos == [] && p.resumos == []
  {
    p := Contexto();
    p.Partilhar();
  }

  // «E o <membro> pode ir nas datas propostas E aceita todos os itens»: passos 3 e 4 completos de um membro.
  method ResponderAceitandoTudo(p: Proposta, m: MembroId)
    requires p.Valid() && p.partilhada && m in p.Respondentes()
    requires p.ItensAtivos() == {I_VOO, I_ALOJAMENTO, I_ATIVIDADES} && |p.itens| == 4
    requires !p.OpinioesAtuais(m)   // ainda não respondeu a esta versão
    modifies p
    ensures p.Valid() && p.Aceita(m)
    // Exatamente: pode nas datas, e «aceito» nos três itens ativos (nada mais).
    ensures p.disponibilidades == old(p.disponibilidades)[m := PodeNasDatas]
    ensures p.opinioes == old(p.opinioes)[m := Opinioes(p.versao, map[I_VOO := true, I_ALOJAMENTO := true, I_ATIVIDADES := true])]
    ensures p.itens == old(p.itens) && p.versao == old(p.versao) && p.partilhada
    ensures p.decisao == old(p.decisao) && p.avisos == old(p.avisos)
  {
    var ok := p.IndicarDisponibilidade(m, PodeNasDatas);
    ok := p.IndicarOpiniao(m, I_VOO, true);
    ok := p.IndicarOpiniao(m, I_ALOJAMENTO, true);
    ok := p.IndicarOpiniao(m, I_ATIVIDADES, true);
  }

  // ---------- Passo principal ----------

  // Cenário: Todos podem ir nas datas propostas e aceitam todos os itens
  method CenarioTodosAceitam()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    var p := ContextoPartilhado();
    // E o Amigo A e o Amigo B podem ir nas datas propostas
    // E o Amigo A e o Amigo B aceitam todos os itens
    ResponderAceitandoTudo(p, AMIGO_A);
    ResponderAceitandoTudo(p, AMIGO_B);
    // Quando o organizador regista na proposta o que o grupo combinou
    var refs := {I_VOO, I_ALOJAMENTO, I_ATIVIDADES};
    var ok := p.RegistarDecisao(ORG, "Vamos de 6 a 10 de março, com voo, hostel e visita guiada", refs);
    // Então todos os membros veem a decisão junto dos itens a que se refere
    assert ok;
    p.MesmaVista();
    assert forall m :: m in p.membros ==> p.VistaDe(m).decisao.Some? && p.VistaDe(m).decisao.value.itens == refs;
    // E o organizador vê que todos responderam e que não há itens em divergência
    assert p.Faltam() == {};
    p.SemRejeicoesSemDivergencias();
    assert p.Divergencias() == {};
  }

  // Negativo: um membro que não é o organizador tenta registar a decisão. Nada fica registado.
  method CenarioSoOrganizadorRegista()
  {
    var p := ContextoPartilhado();
    var ok := p.RegistarDecisao(AMIGO_A, "Eu decido", {I_VOO});
    assert !ok;
    assert p.decisao == None;
  }

  // Cenário: A proposta partilhada mostra o que foi cortado
  method CenarioMostraOQueFoiCortado()
  {
    // Dado que o organizador cortou a visita à mina de sal da proposta   (feito no Contexto)
    var p := Contexto();
    // Quando o organizador partilha a proposta com o grupo
    p.Partilhar();
    // Então cada membro vê os itens, os preços e o total de 294 € por pessoa
    assert forall m :: m in p.membros ==> p.VistaDe(m).itens == p.itens && p.VistaDe(m).totalPorPessoa == 29400;
    // E cada membro vê que a visita à mina de sal foi cortada e porquê
    assert forall m :: m in p.membros ==> p.VistaDe(m).itens[I_MINA].cortado
                                          && p.VistaDe(m).itens[I_MINA].motivoCorte == MOTIVO_MINA;
  }

  // Limite (*a): cortar um item DEPOIS de partilhar cria uma versão nova; quem já tinha aceitado volta a faltar.
  method CenarioCortarDepoisDePartilhar()
  {
    var p := ContextoPartilhado();
    ResponderAceitandoTudo(p, AMIGO_A);
    assert AMIGO_A !in p.Faltam();
    var v := p.versao;
    p.CortarItem(I_ATIVIDADES, "o grupo prefere visitar sozinho");
    assert p.versao == v + 1;
    assert p.TotalPorPessoa() == 22400;           // 294 € - 70 €
    assert |p.itens| == 4 && p.itens[I_ATIVIDADES].cortado;   // o item continua na proposta
    assert AMIGO_A in p.Faltam();                 // a aceitação antiga deixou de contar
    assert AMIGO_A in p.opinioes;                 // mas ficou guardada
  }

  // ---------- Extensão 2a ----------

  // Cenário: Um membro não abre a proposta partilhada
  method CenarioMembroNaoAbre()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    var p := ContextoPartilhado();
    // E o Amigo A não abriu a proposta
    assert AMIGO_A !in p.abertaPor;
    // Quando o organizador envia ao Amigo A um resumo da proposta
    var r := p.EnviarResumo(AMIGO_A);
    // Então o Amigo A recebe um resumo com o total de 294 € por pessoa
    assert r.membro == AMIGO_A && r.totalPorPessoa == 29400;
    // E o organizador continua a ver o Amigo A entre quem ainda não respondeu
    assert AMIGO_A in p.Faltam();
  }

  // Contraste: abrir a proposta também não é responder; só responder tira o membro de «quem falta».
  method CenarioAbrirNaoEResponder()
  {
    var p := ContextoPartilhado();
    p.AbrirProposta(AMIGO_A);
    assert AMIGO_A in p.Faltam();
    ResponderAceitandoTudo(p, AMIGO_A);
    assert AMIGO_A !in p.Faltam();
  }

  // ---------- Extensão 3a ----------

  // Cenário: Um membro não pode ir nas datas propostas
  method CenarioOutrasDatas()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    // E a proposta é para as datas de 6 a 10 de março
    var p := ContextoPartilhado();
    assert p.inicioProposto == 6 && p.fimProposto == 10;
    // Quando o Amigo B indica que não pode nessas datas, mas pode de 13 a 17 de março
    var ok := p.IndicarDisponibilidade(AMIGO_B, OutrasDatas(13, 17));
    // Então o organizador vê, junto da resposta do Amigo B, que ele pode de 13 a 17 de março
    assert ok && p.disponibilidades[AMIGO_B] == OutrasDatas(13, 17);
    // E as datas da proposta continuam a ser de 6 a 10 de março até o organizador decidir refazer a pesquisa
    assert p.inicioProposto == 6 && p.fimProposto == 10;
  }

  // Negativo: datas alternativas ao contrário (17 a 13) são recusadas e nada fica guardado.
  method CenarioOutrasDatasInvalidas()
  {
    var p := ContextoPartilhado();
    var ok := p.IndicarDisponibilidade(AMIGO_B, OutrasDatas(17, 13));
    assert !ok;
    assert AMIGO_B !in p.disponibilidades;
  }

  // ---------- Extensão 4a ----------

  // Cenário: Um membro não aceita um item
  method CenarioNaoAceitaItem()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    var p := ContextoPartilhado();
    // Quando o Amigo A indica que não aceita o alojamento: «dormitório não»
    var ok := p.IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, false);
    // Então todos os membros veem a resposta do Amigo A junto do alojamento
    assert ok;
    assert AMIGO_A in p.OpinioesSobre(I_ALOJAMENTO) && !p.OpinioesSobre(I_ALOJAMENTO)[AMIGO_A];
    // E o organizador vê que há divergência no alojamento
    p.DivergenciaSeAlguemRejeita(I_ALOJAMENTO);
    assert I_ALOJAMENTO in p.Divergencias();
  }

  // Limite: o membro muda de ideia e passa a aceitar; a divergência desaparece.
  method CenarioMudaDeIdeia()
  {
    var p := ContextoPartilhado();
    var ok := p.IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, false);
    p.DivergenciaSeAlguemRejeita(I_ALOJAMENTO);
    assert I_ALOJAMENTO in p.Divergencias();
    ok := p.IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, true);
    assert p.Divergencias() == {};
  }

  // ---------- Extensão 5a ----------

  // Cenário: Os membros demoram a responder
  method CenarioDemoramAResponder()
  {
    // Dado que o organizador partilhou a proposta com o grupo há dois dias   («há dois dias» não é modelado)
    var p := ContextoPartilhado();
    // E o Amigo A já indicou as suas datas e a sua opinião sobre cada item
    ResponderAceitandoTudo(p, AMIGO_A);
    var datasA := p.disponibilidades[AMIGO_A];
    var opinioesA := p.opinioes[AMIGO_A];
    // E o Amigo B ainda não respondeu
    assert !p.Respondeu(AMIGO_B);
    // Quando o organizador consulta as respostas do grupo
    var faltam := p.Faltam();
    // Então o organizador vê que falta a resposta do Amigo B
    assert faltam == {AMIGO_B};
    // E as datas e as opiniões do Amigo A continuam guardadas
    assert p.disponibilidades[AMIGO_A] == datasA && p.opinioes[AMIGO_A] == opinioesA;
  }

  // Limite: ainda ninguém respondeu; faltam todos os que têm de responder (e não o organizador).
  method CenarioNinguemRespondeu()
  {
    var p := ContextoPartilhado();
    assert p.Faltam() == {AMIGO_A, AMIGO_B};
    assert ORG !in p.Faltam();
  }

  // ---------- Extensões 6a e 6b ----------

  // Cenário: O grupo decide ao vivo, à volta de um só telemóvel
  // (ninguém respondeu no Roamly: é também o caso 6b, «há membros que ainda não responderam»)
  method CenarioDecideAoVivo()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    var p := ContextoPartilhado();
    // E o grupo combinou as atividades no café, à volta de um só telemóvel   (fora do sistema)
    // Quando o organizador regista na proposta o que o grupo combinou
    var ok := p.RegistarDecisao(ORG, "Fica a visita guiada", {I_ATIVIDADES});
    // Então todos os membros veem a decisão junto dos itens a que se refere
    assert ok;
    assert forall m :: m in p.membros ==> p.VistaDe(m).decisao == Some(Decisao(p.versao, "Fica a visita guiada", {I_ATIVIDADES}));
    // 6b: os membros que não responderam continuam em falta, e também veem a decisão (linha acima).
    assert p.Faltam() == {AMIGO_A, AMIGO_B};
  }

  // Negativo: registar a decisão antes de partilhar a proposta é recusado.
  method CenarioDecisaoAntesDePartilhar()
  {
    var p := Contexto();
    var ok := p.RegistarDecisao(ORG, "Cedo demais", {I_VOO});
    assert !ok && p.decisao == None;
  }

  // ---------- Extensão *b ----------

  // Cenário: O preço de um voo sobe enquanto o grupo decide
  method CenarioPrecoSobe()
  {
    // Dado que o organizador partilhou a proposta com o grupo
    var p := ContextoPartilhado();
    // E o Amigo B ainda não respondeu
    assert !p.Respondeu(AMIGO_B);
    // Quando o preço do voo sobe 19 € por pessoa
    p.SubirPreco(I_VOO, 12000 + 1900);
    // Então o organizador e os membros são avisados de que o voo subiu 19 € por pessoa
    // E o aviso diz só de quanto subiu, sem mensagens de urgência   (o tipo Aviso só tem item e subida)
    assert forall m :: m in p.membros ==> p.VistaDe(m).avisos == [SubidaDePreco(I_VOO, 1900)];
    // E todos os membros veem na proposta o novo total de 313 € por pessoa
    assert forall m :: m in p.membros ==> p.VistaDe(m).totalPorPessoa == 31300;
    assert AMIGO_B in p.Faltam();
  }

  // Conflito *b vs passos 3/4, nas duas ordens possíveis.
  method CenarioOrdemRespostaESubida()
  {
    // Ordem 1: o Amigo A aceita tudo e depois o voo sobe -> a aceitação era de outra versão, o Amigo A volta a faltar.
    var p1 := ContextoPartilhado();
    ResponderAceitandoTudo(p1, AMIGO_A);
    p1.SubirPreco(I_VOO, 13900);
    assert AMIGO_A in p1.Faltam() && !p1.Aceita(AMIGO_A);
    assert AMIGO_A in p1.opinioes;   // a resposta antiga continua guardada

    // Ordem 2: o voo sobe e depois o Amigo A aceita tudo -> aceitou a versão atual, já não falta.
    var p2 := ContextoPartilhado();
    p2.SubirPreco(I_VOO, 13900);
    ResponderAceitandoTudo(p2, AMIGO_A);
    assert AMIGO_A !in p2.Faltam() && p2.Aceita(AMIGO_A);
  }

  // Interação sem ordem fixa: os membros respondem em qualquer ordem, e cada um pode dar as datas antes ou depois
  // das opiniões. Todas as ordens deixam o organizador a ver o mesmo.
  method CenarioOrdemDasRespostas()
  {
    // Ordem 1: Amigo A (datas -> opinião), depois Amigo B (datas -> opinião)
    var p1 := ContextoPartilhado();
    var ok := p1.IndicarDisponibilidade(AMIGO_A, PodeNasDatas);
    ok := p1.IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, false);
    ok := p1.IndicarDisponibilidade(AMIGO_B, OutrasDatas(13, 17));
    ok := p1.IndicarOpiniao(AMIGO_B, I_VOO, true);

    // Ordem 2: Amigo B (opinião -> datas), depois Amigo A (opinião -> datas)
    var p2 := ContextoPartilhado();
    ok := p2.IndicarOpiniao(AMIGO_B, I_VOO, true);
    ok := p2.IndicarDisponibilidade(AMIGO_B, OutrasDatas(13, 17));
    ok := p2.IndicarOpiniao(AMIGO_A, I_ALOJAMENTO, false);
    ok := p2.IndicarDisponibilidade(AMIGO_A, PodeNasDatas);

    // O estado das respostas é o mesmo, e por isso também o que o organizador vê.
    assert p1.disponibilidades == p2.disponibilidades;
    assert p1.opinioes == p2.opinioes;
    assert p1.Faltam() == p2.Faltam() == {AMIGO_A, AMIGO_B};   // ninguém deu opinião sobre todos os itens
    assert p1.Divergencias() == p2.Divergencias() == {I_ALOJAMENTO};
  }

  method Main()
  {
    CenarioTodosAceitam();             print "ok  passo principal: todos aceitam\n";
    CenarioSoOrganizadorRegista();     print "ok  negativo: só o organizador regista a decisão\n";
    CenarioMostraOQueFoiCortado();     print "ok  passo principal: a proposta mostra o que foi cortado\n";
    CenarioCortarDepoisDePartilhar();  print "ok  *a: cortar depois de partilhar cria uma versão nova\n";
    CenarioMembroNaoAbre();            print "ok  2a: um membro não abre a proposta\n";
    CenarioAbrirNaoEResponder();       print "ok  2a: abrir não é responder\n";
    CenarioOutrasDatas();              print "ok  3a: um membro só pode noutras datas\n";
    CenarioOutrasDatasInvalidas();     print "ok  negativo: datas alternativas inválidas recusadas\n";
    CenarioNaoAceitaItem();            print "ok  4a: um membro não aceita um item\n";
    CenarioMudaDeIdeia();              print "ok  4a: mudar de ideia tira a divergência\n";
    CenarioDemoramAResponder();        print "ok  5a: os membros demoram a responder\n";
    CenarioNinguemRespondeu();         print "ok  5a: ninguém respondeu\n";
    CenarioDecideAoVivo();             print "ok  6a/6b: o grupo decide ao vivo, com membros em falta\n";
    CenarioDecisaoAntesDePartilhar();  print "ok  negativo: não há decisão antes de partilhar\n";
    CenarioPrecoSobe();                print "ok  *b: o preço do voo sobe\n";
    CenarioOrdemRespostaESubida();     print "ok  *b: as duas ordens de resposta e subida\n";
    CenarioOrdemDasRespostas();        print "ok  passos 3/4: a ordem das respostas não importa\n";
  }
}

// =====================================================================================================
// 9. DEPOIS DO CÓDIGO (passo 7 do prompt do tutorial)
// =====================================================================================================
//
// (a) Pressupostos
//   - Quem tem de responder são os membros menos o organizador (Respondentes()). O UC-04 põe os «membros do grupo»
//     como ator secundário que responde e o organizador como quem regista; o BDD («o organizador vê que todos
//     responderam» depois de só o Amigo A e o Amigo B responderem) confirma.
//   - «Respondeu» = deu as datas E deu opinião, na versão atual, sobre todos os itens não cortados. O UC diz «quem já
//     respondeu» sem dizer se uma resposta parcial conta; o cenário 5a («indicou as suas datas e a sua opinião sobre
//     cada item») sugere que só a completa conta.
//   - A versão é da proposta inteira: qualquer alteração de item invalida a aceitação de todos os itens, não só do
//     item alterado. É a leitura literal de *a («a versão atualizada») e do requisito (iii).
//   - Itens de exemplo (120 € + 104 € + 70 €, mina de sal 90 €) e o motivo do corte da mina são inventados; do BDD vêm
//     só 294 €, 300 €, 19 € e 313 €, as datas e os nomes.
//   - Datas contadas a partir de 28 de fevereiro (dia N = N de março), só para os exemplos se lerem como o BDD.
//
// (b) O que a funcionalidade deixa ambíguo
//   - Se as divergências antigas (de uma versão anterior) ainda devem aparecer ao organizador. Aqui não aparecem:
//     Divergencias() só olha para a versão atual. Ficam guardadas em `opinioes`.
//   - Se uma decisão registada deixa de valer quando o preço sobe depois. Aqui fica guardada, ligada à sua versão, e
//     DecisaoAtual() passa a ser falso. O UC-04 não diz o que o organizador vê nesse caso.
//   - Se, quando um membro volta a responder depois de uma versão nova, as datas que deu antes continuam a contar.
//     Aqui continuam (a disponibilidade não tem versão); só as opiniões têm.
//   - *b com o limite: 313 € passa o limite de 300 €. O aviso de limite é da F1 (UC-02 4b); aqui não se modela
//     (lacuna já registada no AI log da Entrega 2).
//
// (c) O que o modelo deixa de fora, de propósito
//   - O canal («que se lê na própria conversa do grupo»), o tempo («há dois dias»), o café e o telemóvel (6a): não são
//     estado do sistema.
//   - O prazo para decidir (5b, Release 2) e o limite por pessoa (F1/F3).
//   - Notificações reais: «avisados» é o aviso ficar na Vista que todos os membros veem.
//   - Juntar itens novos, trocar a opção por outra da área 2 (4a) é modelado como AlterarItem sobre o mesmo índice.
//   - O transporte até ao aeroporto no total por pessoa (glossário): é da F1.
// =====================================================================================================
