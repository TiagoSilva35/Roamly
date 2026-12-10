// =====================================================================================================
// F3. Limites da viagem (UC-01: «Definir os limites da viagem»)
// Roamly · Entrega 3 · Responsável: Tiago (T3) · Revisor: Gonçalo
//
// Gerado com IA seguindo o tutorial «From BDD to Dafny» (RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf,
// nesta pasta) e as regras de AGENTS.md. Verificar com ./verify.sh (Dafny 4.11.0).
// Fontes: UC-01 em ../../2nd_submission/casos_de_uso/corrigidos/ e a funcionalidade BDD abaixo.
// =====================================================================================================
//
// -----------------------------------------------------------------------------------------------------
// 1. A FUNCIONALIDADE (texto integral de ../../2nd_submission/bdd/UC-01-define-the-trip-limits.feature)
// -----------------------------------------------------------------------------------------------------
//
// # language: pt
// @UC-01
// Funcionalidade: Definir os limites da viagem
//   Como organizador(a) do grupo
//   Quero indicar quanto cada pessoa pode gastar e em que datas o grupo pode viajar
//   Para que tudo o que eu juntar à viagem seja comparado com o orçamento e as datas do grupo
//
//   Contexto:
//     Dado que existe uma ideia de viagem guardada: «Cracóvia por 150 €»
//     E a viagem ainda não tem destino
//
//   @passo-principal @US-02
//   Cenário: O grupo sabe quanto cada pessoa pode gastar
//     Dado que o grupo pode gastar até 300 € por pessoa
//     Quando o organizador indica o limite de 300 € por pessoa
//     Então o organizador vê na viagem o limite de 300 € por pessoa
//
//   @passo-principal @US-02 @US-28
//   Cenário: O grupo sabe em que datas pode viajar
//     Dado que a viagem tem o limite de 300 € por pessoa
//     E o grupo pode viajar de 6 a 17 de março
//     Quando o organizador indica a janela de datas de 6 a 17 de março
//     Então o organizador vê na viagem a janela de datas de 6 a 17 de março
//
//   @ext-1a @US-02
//   Cenário: Ainda não se sabe quanto o grupo pode gastar
//     Dado que o Amigo B respondeu «depende do preço»
//     E a viagem não tem limite por pessoa
//     Quando o organizador junta uma oferta de voo à viagem
//     Então o organizador é lembrado de que não há limite com que comparar a oferta
//     E a oferta não é comparada com nenhum limite por pessoa
//
//   @ext-3a @US-28
//   Cenário: O grupo pode ir em qualquer altura de um mês
//     Dado que o grupo pode viajar em qualquer altura de março: «mês inteiro»
//     Quando o organizador indica todo o mês de março como janela de datas
//     Então o organizador vê na viagem a janela de datas de 1 a 31 de março
//     E a viagem continua sem destino
//
//   @ext-*a @US-28
//   Cenário: As datas possíveis mudam depois de já haver opções na viagem
//     Dado que a viagem tem o limite de 300 € por pessoa e a janela de datas de 6 a 17 de março
//     E a viagem já tem duas opções de voo: uma a 6 de março e outra a 13 de março
//     E o Amigo B só pode a partir de sexta-feira, 13 de março
//     Quando o organizador indica a nova janela de datas de 13 a 17 de março
//     Então o organizador é avisado de que o voo de 6 de março ficou fora das datas possíveis
//     E o voo de 13 de março continua dentro das datas possíveis
//     E o limite de 300 € por pessoa continua guardado
//
// -----------------------------------------------------------------------------------------------------
// 2. MAPA: CADA PASSO GIVEN/WHEN/THEN -> ELEMENTO DAFNY QUE O REALIZA
// -----------------------------------------------------------------------------------------------------
//
// Passo BDD                                                         | Elemento Dafny
// ------------------------------------------------------------------|---------------------------------------------
// Contexto: existe uma ideia de viagem guardada «Cracóvia por 150 €» | Contexto(): v.ideia == IDEIA (const)
// Contexto: a viagem ainda não tem destino                          | Contexto(): v.destino == None
// Dado que o grupo pode gastar até 300 € por pessoa                 | (condição do grupo, fora do sistema: é o gatilho)
// Quando o organizador indica o limite de 300 € por pessoa          | DefinirLimite(30000)
// Então o organizador vê na viagem o limite de 300 € por pessoa     | ok ==> limitePorPessoa == Some(30000)
// Dado que a viagem tem o limite de 300 € por pessoa                | v.limitePorPessoa == Some(30000)
// E o grupo pode viajar de 6 a 17 de março                          | (condição do grupo, fora do sistema)
// Quando o organizador indica a janela de datas de 6 a 17 de março  | DefinirJanela(6, 17)
// Então o organizador vê na viagem a janela de datas de 6 a 17      | ok ==> janela == Some(Janela(6, 17))
// Dado que o Amigo B respondeu «depende do preço»                   | (conversa do grupo, fora do sistema)
// E a viagem não tem limite por pessoa                              | v.limitePorPessoa == None
// Quando o organizador junta uma oferta de voo à viagem             | JuntarOpcao(o)
// Então o organizador é lembrado de que não há limite ...           | lembreteSemLimite <==> limitePorPessoa.None?
// E a oferta não é comparada com nenhum limite por pessoa           | ComparacaoDe(i) == SemLimite; lema SoComparaComLimiteIndicado
// Dado que o grupo pode viajar em qualquer altura de março          | (condição do grupo, fora do sistema)
// Quando o organizador indica todo o mês de março como janela       | DefinirJanela(1, 31)
// Então o organizador vê na viagem a janela de datas de 1 a 31      | ok ==> janela == Some(Janela(1, 31))
// E a viagem continua sem destino                                   | DefinirJanela: ensures destino == old(destino)
// Dado ... limite de 300 € e a janela de datas de 6 a 17 de março   | DefinirLimite(30000); DefinirJanela(6, 17)
// E a viagem já tem duas opções de voo: a 6 e a 13 de março         | JuntarOpcao(voo [6]); JuntarOpcao(voo [13])
// E o Amigo B só pode a partir de sexta-feira, 13 de março          | (conversa do grupo, fora do sistema: é o gatilho de *a)
// Quando o organizador indica a nova janela de datas de 13 a 17     | DefinirJanela(13, 17)
// Então ... avisado de que o voo de 6 de março ficou fora           | ficaramFora == ForaDasDatas(); 0 in ficaramFora
// E o voo de 13 de março continua dentro das datas possíveis        | 1 !in ficaramFora
// E o limite de 300 € por pessoa continua guardado                  | DefinirJanela: ensures limitePorPessoa == old(limitePorPessoa)
//
// -----------------------------------------------------------------------------------------------------
// 3. REQUISITOS DA TAREFA T3 (TODO.md, relatório §3.3) -> ELEMENTO DAFNY
// -----------------------------------------------------------------------------------------------------
// (i)   a janela é válida (início <= fim); o limite, quando existe, é positivo   | Valid() (1), (2); DefinirLimite e
//                                                                               |   DefinirJanela recusam o resto (ok)
// (ii)  sem limite, nenhuma opção é comparada com um limite (1a, garantia       | CompararComLimite, ComparacaoDe;
//       mínima)                                                                 |   lema SoComparaComLimiteIndicado
// (iii) uma opção está fora da janela sse alguma das suas datas está fora (3a)  | ForaDaJanela
// (iv)  depois de mudar a janela, as assinaladas são exatamente as que ficaram  | Valid() (3): assinaladas == ForaDasDatas();
//       fora, e nenhuma opção é apagada (*a)                                    |   DefinirJanela: opcoes == old(opcoes)
// Garantia mínima: o limite e as datas já indicados ficam guardados             | frames de cada método; um pedido
//                                                                               |   recusado (ok == false) não muda nada
//
// -----------------------------------------------------------------------------------------------------
// 4. INTERAÇÃO ENTRE CENÁRIOS
// -----------------------------------------------------------------------------------------------------
// - Todos partilham uma só Viagem (restrição técnica do tutorial). O limite é escrito por 1/1a, a janela por 3/3a/*a,
//   as opções por 1a e *a (JuntarOpcao). Todos preservam Valid(), em especial «assinaladas == ForaDasDatas()».
// - Sem ordem fixa: o UC dá a ordem 1-2 e depois 3-4, mas 1a salta o limite e o limite pode vir mais tarde. O limite
//   e a janela não dependem um do outro: CenarioOrdemLimiteEJanela verifica que as duas ordens dão o mesmo estado.
// - Juntar opções antes ou depois de definir a janela: as assinaladas são as mesmas nas duas ordens
//   (CenarioOrdemOpcoesEJanela). É o invariante (3) que o garante: assinaladas é recalculado por cada método que
//   muda a janela ou as opções.
// - Conflito possível: *a (mudar a janela) podia «apagar» opções que ficaram fora. O invariante e o ensures
//   «opcoes == old(opcoes)» impedem-no: as opções ficam, só passam a estar assinaladas.
//
// Convenções: valores em cêntimos (nat); datas em dias (nat) contados a partir de 28 de fevereiro, para que o dia N
// seja «N de março» nos exemplos. Nomes do glossário da Entrega 2 (Viagem, Ideia, Orçamento/limite por pessoa,
// Opção, Preço).
// =====================================================================================================

module LimitesViagem {

  // ---------------------------------------------------------------------------------------------------
  // Tipos do domínio
  // ---------------------------------------------------------------------------------------------------

  // Dinheiro em cêntimos (convenção da Entrega 3).
  type Cents = nat

  // Data como número de dias desde a data de referência (ver convenções no cabeçalho).
  type Dia = nat

  // Valor opcional: o limite e a janela podem ainda não ter sido indicados (1a).
  datatype Option<T> = None | Some(value: T)

  // A janela de datas em que o grupo pode viajar (passo 3). Válida se início <= fim (requisito (i)).
  datatype Janela = Janela(inicio: Dia, fim: Dia)

  // Os três tipos de Opção do glossário. Só serve para leitura; nenhuma regra depende do tipo.
  datatype TipoOpcao = Voo | Alojamento | Atividade

  // Uma opção juntada à viagem (glossário «Opção»): preço por pessoa e as datas em que acontece (ida, volta,
  // noites...). Uma lista de datas porque a regra 3a fala de «alguma das suas datas».
  datatype Opcao = Opcao(nome: string, tipo: TipoOpcao, precoPorPessoa: Cents, datas: seq<Dia>)

  // Resultado de comparar uma opção com o limite por pessoa. SemLimite é o caso 1a: não há com que comparar.
  datatype Comparacao = SemLimite | DentroDoLimite | AcimaDoLimite

  // ---------------------------------------------------------------------------------------------------
  // Regras de negócio com nome (usadas pela especificação e pela implementação)
  // ---------------------------------------------------------------------------------------------------

  // Requisito (i): uma janela é válida se começa antes de (ou no dia em que) acaba.
  predicate JanelaValida(j: Janela)
  {
    j.inicio <= j.fim
  }

  // Requisito (i): um limite por pessoa, quando existe, é positivo. Um limite de 0 € não é um limite.
  predicate LimiteValido(l: Cents)
  {
    l > 0
  }

  // O dia d está dentro da janela j (os extremos contam: «de 13 a 17» inclui o dia 13).
  predicate DiaDentro(d: Dia, j: Janela)
  {
    j.inicio <= d <= j.fim
  }

  // Requisito (iii): uma opção está fora da janela se e só se alguma das suas datas está fora.
  predicate ForaDaJanela(o: Opcao, j: Janela)
  {
    exists k :: 0 <= k < |o.datas| && !DiaDentro(o.datas[k], j)
  }

  // Requisito (ii): comparar uma opção com o limite. Sem limite, o resultado é SemLimite: a opção não é comparada
  // com nenhum valor. Com limite l, compara com l e só com l.
  function CompararComLimite(o: Opcao, limite: Option<Cents>): Comparacao
  {
    match limite
    case None => SemLimite
    case Some(l) => if o.precoPorPessoa <= l then DentroDoLimite else AcimaDoLimite
  }

  // ---------------------------------------------------------------------------------------------------
  // O estado: uma só classe, a Viagem (glossário: a raiz do contexto de planeamento)
  // ---------------------------------------------------------------------------------------------------

  class Viagem {

    // A ideia que deu início à viagem (pré-condição do UC-01, US-01). Não muda.
    const ideia: string

    // Destino. O UC-01 não o fixa («a viagem ainda não precisa de ter destino»); nenhum método daqui o muda.
    var destino: Option<string>

    // Passos 1-2: quanto cada pessoa pode gastar. None = ainda não se sabe (1a).
    var limitePorPessoa: Option<Cents>

    // Passos 3-4: em que datas o grupo pode viajar. None = ainda não indicada.
    var janela: Option<Janela>

    // As opções juntadas à viagem, por ordem. Nunca se apagam aqui (requisito (iv)).
    var opcoes: seq<Opcao>

    // Índices das opções assinaladas como fora das datas possíveis (aviso de *a, US-28). Guardado para a
    // implementação não ter de recalcular a cada leitura; o invariante (3) garante que é sempre o conjunto certo.
    var assinaladas: set<nat>

    // -------------------------------------------------------------------------------------------------
    // Funções de leitura (especificação). Compiladas: a implementação pode usá-las.
    // -------------------------------------------------------------------------------------------------

    // Requisito (iv): as opções que estão fora da janela atual. Sem janela, nenhuma está fora (não se compara com
    // uma janela que o organizador não indicou, como no limite).
    function ForaDasDatas(): set<nat>
      reads this
    {
      if janela.None? then {} else set i: nat | i < |opcoes| && ForaDaJanela(opcoes[i], janela.value)
    }

    // Requisito (ii): como a opção i é comparada com o limite da viagem.
    function ComparacaoDe(i: nat): Comparacao
      requires i < |opcoes|
      reads this
    {
      CompararComLimite(opcoes[i], limitePorPessoa)
    }

    // -------------------------------------------------------------------------------------------------
    // Invariante de classe. Todos os métodos o assumem e o restabelecem.
    // -------------------------------------------------------------------------------------------------
    ghost predicate Valid()
      reads this
    {
      // (1) O limite por pessoa, quando existe, é positivo. [requisito (i)]
      (limitePorPessoa.Some? ==> LimiteValido(limitePorPessoa.value))
      // (2) A janela de datas, quando existe, é válida (início <= fim). [requisito (i)]
      && (janela.Some? ==> JanelaValida(janela.value))
      // (3) As opções assinaladas são exatamente as que estão fora da janela atual: nem uma a mais (um aviso falso),
      //     nem uma a menos (um voo fora das datas sem aviso). [requisito (iv)]
      && assinaladas == ForaDasDatas()
    }

    // Garantia mínima: nenhuma opção é comparada com um limite que o organizador não indicou. Se uma comparação
    // deu Dentro/Acima, então há limite, e foi com esse limite que se comparou.
    lemma SoComparaComLimiteIndicado()
      ensures forall i: nat :: i < |opcoes| && ComparacaoDe(i) != SemLimite ==> limitePorPessoa.Some?
      ensures limitePorPessoa.None? ==> forall i: nat :: i < |opcoes| ==> ComparacaoDe(i) == SemLimite
    {
    }

    // -------------------------------------------------------------------------------------------------
    // Construção (o Contexto do BDD: existe uma ideia guardada, sem destino)
    // -------------------------------------------------------------------------------------------------
    constructor (ideiaGuardada: string)
      ensures Valid()
      ensures ideia == ideiaGuardada && destino == None
      ensures limitePorPessoa == None && janela == None && opcoes == [] && assinaladas == {}
    {
      ideia := ideiaGuardada;
      destino := None;
      limitePorPessoa := None;
      janela := None;
      opcoes := [];
      assinaladas := {};
    }

    // -------------------------------------------------------------------------------------------------
    // Passos 1-2: «o organizador indica o limite de 300 € por pessoa» / «o sistema guarda-o na viagem»
    // Devolve ok == false, sem mudar nada, se o valor não for um limite válido (0 €).
    // -------------------------------------------------------------------------------------------------
    method DefinirLimite(valor: Cents) returns (ok: bool)
      requires Valid()
      modifies this
      ensures Valid()
      ensures ok <==> LimiteValido(valor)
      // «o organizador vê na viagem o limite de 300 € por pessoa»
      ensures ok ==> limitePorPessoa == Some(valor)
      // Garantia mínima: um pedido recusado não apaga o limite que já havia.
      ensures !ok ==> limitePorPessoa == old(limitePorPessoa)
      // O limite não mexe nas datas, nas opções, nas assinaladas nem no destino.
      ensures janela == old(janela) && opcoes == old(opcoes) && assinaladas == old(assinaladas)
      ensures destino == old(destino)
    {
      if LimiteValido(valor) {
        limitePorPessoa := Some(valor);
        ok := true;
      } else {
        ok := false;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // Passos 3-4, 3a, *a: «o organizador indica a (nova) janela de datas»
    // Devolve ok == false, sem mudar nada, se início > fim. Se ok, devolve as opções que ficaram fora (o aviso).
    // -------------------------------------------------------------------------------------------------
    method DefinirJanela(inicio: Dia, fim: Dia) returns (ok: bool, ficaramFora: set<nat>)
      requires Valid()
      modifies this
      ensures Valid()
      ensures ok <==> JanelaValida(Janela(inicio, fim))
      // «o organizador vê na viagem a janela de datas de 6 a 17 de março»
      ensures ok ==> janela == Some(Janela(inicio, fim))
      // *a: «é avisado de que o voo de 6 de março ficou fora»: o aviso são exatamente as opções fora da nova janela.
      ensures ok ==> ficaramFora == ForaDasDatas() == assinaladas
      // Garantia mínima: um pedido recusado não muda a janela que já havia, nem avisa de nada.
      ensures !ok ==> janela == old(janela) && assinaladas == old(assinaladas) && ficaramFora == {}
      // *a: nenhuma opção é apagada; «o limite de 300 € por pessoa continua guardado»; 3a: «continua sem destino».
      ensures opcoes == old(opcoes)
      ensures limitePorPessoa == old(limitePorPessoa)
      ensures destino == old(destino)
    {
      if !JanelaValida(Janela(inicio, fim)) {
        return false, {};
      }
      var nova := Janela(inicio, fim);
      // O ciclo está num método à parte, sem `modifies`: dentro de um método que modifica `this`, o Dafny assume que
      // um ciclo pode mudar qualquer campo, e perdiam-se as garantias sobre o limite e o destino.
      var fora := OpcoesFora(opcoes, nova);
      janela := Some(nova);
      assinaladas := fora;
      ok, ficaramFora := true, fora;
    }

    // -------------------------------------------------------------------------------------------------
    // 1a: «o organizador junta uma oferta de voo à viagem»
    // (Juntar opções é do caso de uso «Adicionar uma oferta por ligação»; está aqui porque os avisos de 1a e de
    // US-28 acontecem nessa altura, nota 4 do UC-01.)
    // -------------------------------------------------------------------------------------------------
    method JuntarOpcao(o: Opcao) returns (lembreteSemLimite: bool, foraDasDatas: bool)
      requires Valid()
      modifies this
      ensures Valid()
      ensures opcoes == old(opcoes) + [o]
      // «o organizador é lembrado de que não há limite com que comparar a oferta» se e só se não há limite.
      ensures lembreteSemLimite <==> limitePorPessoa.None?
      // «a oferta não é comparada com nenhum limite por pessoa»: a comparação usa o limite da viagem, se houver.
      ensures ComparacaoDe(|opcoes| - 1) == CompararComLimite(o, limitePorPessoa)
      // US-28: a opção nova é assinalada se e só se há janela e a opção fica fora dela.
      ensures foraDasDatas <==> (janela.Some? && ForaDaJanela(o, janela.value))
      ensures assinaladas == old(assinaladas) + (if foraDasDatas then {|opcoes| - 1} else {})
      ensures limitePorPessoa == old(limitePorPessoa) && janela == old(janela) && destino == old(destino)
    {
      lembreteSemLimite := limitePorPessoa.None?;
      foraDasDatas := false;
      if janela.Some? {
        foraDasDatas := EstaFora(o, janela.value);
      }
      var novo := |opcoes|;
      opcoes := opcoes + [o];
      if foraDasDatas {
        assinaladas := assinaladas + {novo};
      }
      // As opções antigas não mudaram, por isso continuam fora (ou dentro) como antes.
      assert forall j :: 0 <= j < novo ==> opcoes[j] == old(opcoes)[j];
    }

    // Implementação executável de ForaDasDatas para uma janela dada: percorre as opções uma vez.
    static method OpcoesFora(ops: seq<Opcao>, j: Janela) returns (fora: set<nat>)
      ensures fora == set i: nat | i < |ops| && ForaDaJanela(ops[i], j)
    {
      fora := {};
      var i := 0;
      while i < |ops|
        invariant 0 <= i <= |ops|
        // O verificador precisa deste invariante: `fora` são as opções fora da janela entre as já vistas.
        invariant fora == set k: nat | k < i && ForaDaJanela(ops[k], j)
      {
        var f := EstaFora(ops[i], j);
        if f {
          fora := fora + {i};
        }
        i := i + 1;
      }
    }

    // Implementação executável de ForaDaJanela: percorre as datas da opção até encontrar uma fora.
    static method EstaFora(o: Opcao, j: Janela) returns (fora: bool)
      ensures fora == ForaDaJanela(o, j)
    {
      var k := 0;
      while k < |o.datas|
        invariant 0 <= k <= |o.datas|
        // Todas as datas vistas até aqui estão dentro (senão já tínhamos saído).
        invariant forall t :: 0 <= t < k ==> DiaDentro(o.datas[t], j)
      {
        if !DiaDentro(o.datas[k], j) {
          return true;
        }
        k := k + 1;
      }
      return false;
    }
  }

  // =====================================================================================================
  // CENÁRIOS EXECUTÁVEIS: um método por cenário, escrito como Dado/Quando/Então, cada «Então» com um assert.
  // Cada cenário positivo tem ao lado um negativo ou de limite. O Main corre todos.
  // =====================================================================================================

  const IDEIA: string := "Cracóvia por 150 €"
  const LIMITE_300: Cents := 30000

  // Pressuposto: o BDD não dá os preços dos voos; os valores são ilustrativos (ver 9.a).
  const VOO_6_MARCO: Opcao := Opcao("Voo a 6 de março", Voo, 9800, [6])
  const VOO_13_MARCO: Opcao := Opcao("Voo a 13 de março", Voo, 11200, [13])

  // Contexto: «existe uma ideia de viagem guardada: Cracóvia por 150 € / E a viagem ainda não tem destino»
  method Contexto() returns (v: Viagem)
    ensures fresh(v) && v.Valid()
    ensures v.ideia == IDEIA && v.destino == None
    ensures v.limitePorPessoa == None && v.janela == None && v.opcoes == [] && v.assinaladas == {}
  {
    v := new Viagem(IDEIA);
  }

  // ---------- Passo principal: limite ----------

  // Cenário: O grupo sabe quanto cada pessoa pode gastar
  method CenarioLimite()
  {
    var v := Contexto();
    // Dado que o grupo pode gastar até 300 € por pessoa   (condição do grupo)
    // Quando o organizador indica o limite de 300 € por pessoa
    var ok := v.DefinirLimite(LIMITE_300);
    // Então o organizador vê na viagem o limite de 300 € por pessoa
    assert ok && v.limitePorPessoa == Some(30000);
  }

  // Negativo: um limite de 0 € é recusado; a viagem continua sem limite.
  method CenarioLimiteZero()
  {
    var v := Contexto();
    var ok := v.DefinirLimite(0);
    assert !ok && v.limitePorPessoa == None;
  }

  // ---------- Passo principal: janela ----------

  // Cenário: O grupo sabe em que datas pode viajar
  method CenarioJanela()
  {
    var v := Contexto();
    // Dado que a viagem tem o limite de 300 € por pessoa
    var ok := v.DefinirLimite(LIMITE_300);
    // E o grupo pode viajar de 6 a 17 de março   (condição do grupo)
    // Quando o organizador indica a janela de datas de 6 a 17 de março
    var fora;
    ok, fora := v.DefinirJanela(6, 17);
    // Então o organizador vê na viagem a janela de datas de 6 a 17 de março
    assert ok && v.janela == Some(Janela(6, 17));
    assert v.limitePorPessoa == Some(30000);
  }

  // Negativo: uma janela ao contrário (17 a 6) é recusada; a janela que já havia fica guardada.
  method CenarioJanelaInvalida()
  {
    var v := Contexto();
    var ok, fora := v.DefinirJanela(6, 17);
    ok, fora := v.DefinirJanela(17, 6);
    assert !ok && fora == {};
    assert v.janela == Some(Janela(6, 17));
  }

  // ---------- Extensão 1a ----------

  // Cenário: Ainda não se sabe quanto o grupo pode gastar
  method CenarioSemLimite()
  {
    var v := Contexto();
    // Dado que o Amigo B respondeu «depende do preço»   (conversa do grupo)
    // E a viagem não tem limite por pessoa
    assert v.limitePorPessoa == None;
    // Quando o organizador junta uma oferta de voo à viagem
    var lembrete, fora := v.JuntarOpcao(VOO_6_MARCO);
    // Então o organizador é lembrado de que não há limite com que comparar a oferta
    assert lembrete;
    // E a oferta não é comparada com nenhum limite por pessoa
    assert v.ComparacaoDe(0) == SemLimite;
    v.SoComparaComLimiteIndicado();
  }

  // Contraste: com limite, a oferta é comparada com ele e não há lembrete. Dentro e acima do limite.
  method CenarioComLimiteCompara()
  {
    var v := Contexto();
    var ok := v.DefinirLimite(LIMITE_300);
    var lembrete, fora := v.JuntarOpcao(VOO_6_MARCO);                         // 98 €
    assert !lembrete && v.ComparacaoDe(0) == DentroDoLimite;
    lembrete, fora := v.JuntarOpcao(Opcao("Pacote caro", Alojamento, 35000, [6, 10]));   // 350 €
    assert v.ComparacaoDe(1) == AcimaDoLimite;
  }

  // ---------- Extensão 3a ----------

  // Cenário: O grupo pode ir em qualquer altura de um mês
  method CenarioMesInteiro()
  {
    var v := Contexto();
    // Dado que o grupo pode viajar em qualquer altura de março: «mês inteiro»   (condição do grupo)
    // Quando o organizador indica todo o mês de março como janela de datas
    var ok, fora := v.DefinirJanela(1, 31);
    // Então o organizador vê na viagem a janela de datas de 1 a 31 de março
    assert ok && v.janela == Some(Janela(1, 31));
    // E a viagem continua sem destino
    assert v.destino == None;
  }

  // Limite: uma janela de um só dia (início == fim) é válida.
  method CenarioJanelaDeUmDia()
  {
    var v := Contexto();
    var ok, fora := v.DefinirJanela(13, 13);
    assert ok && v.janela == Some(Janela(13, 13));
  }

  // ---------- Extensão *a ----------

  // Cenário: As datas possíveis mudam depois de já haver opções na viagem
  method CenarioDatasMudam()
  {
    var v := Contexto();
    // Dado que a viagem tem o limite de 300 € por pessoa e a janela de datas de 6 a 17 de março
    var ok := v.DefinirLimite(LIMITE_300);
    var fora;
    ok, fora := v.DefinirJanela(6, 17);
    // E a viagem já tem duas opções de voo: uma a 6 de março e outra a 13 de março
    var lembrete, foraNova := v.JuntarOpcao(VOO_6_MARCO);
    lembrete, foraNova := v.JuntarOpcao(VOO_13_MARCO);
    assert v.assinaladas == {};   // as duas estão dentro de 6 a 17
    // E o Amigo B só pode a partir de sexta-feira, 13 de março   (conversa do grupo)
    // Quando o organizador indica a nova janela de datas de 13 a 17 de março
    ok, fora := v.DefinirJanela(13, 17);
    // Então o organizador é avisado de que o voo de 6 de março ficou fora das datas possíveis
    assert ok;
    assert !DiaDentro(VOO_6_MARCO.datas[0], Janela(13, 17));   // testemunha de ForaDaJanela: a data 6 está fora
    assert !ForaDaJanela(VOO_13_MARCO, Janela(13, 17));
    assert 0 in fora;
    // E o voo de 13 de março continua dentro das datas possíveis
    assert 1 !in fora;
    assert fora == {0};
    // E o limite de 300 € por pessoa continua guardado
    assert v.limitePorPessoa == Some(30000);
    // (requisito (iv)) nenhuma opção foi apagada
    assert v.opcoes == [VOO_6_MARCO, VOO_13_MARCO];
  }

  // Limite: uma opção com uma só data fora (o regresso a 18) fica fora (requisito (iii)); e voltar à janela larga
  // tira o aviso: as assinaladas são recalculadas, não se acumulam.
  method CenarioUmaDataForaEJanelaVolta()
  {
    var v := Contexto();
    var ok, fora := v.DefinirJanela(13, 17);
    var idaEVolta := Opcao("Ida 13, volta 18", Voo, 15000, [13, 18]);
    var lembrete, foraNova := v.JuntarOpcao(idaEVolta);
    assert !DiaDentro(idaEVolta.datas[1], Janela(13, 17));   // testemunha: o regresso a 18 está fora
    assert foraNova && v.assinaladas == {0};
    ok, fora := v.DefinirJanela(6, 20);
    assert !ForaDaJanela(v.opcoes[0], Janela(6, 20));
    assert fora == {} && v.assinaladas == {};
  }

  // ---------- Interação entre cenários: ordens possíveis ----------

  // O limite e a janela não dependem um do outro: as duas ordens dão a mesma viagem.
  method CenarioOrdemLimiteEJanela()
  {
    var v1 := Contexto();
    var ok := v1.DefinirLimite(LIMITE_300);
    var fora;
    ok, fora := v1.DefinirJanela(6, 17);

    var v2 := Contexto();
    ok, fora := v2.DefinirJanela(6, 17);
    ok := v2.DefinirLimite(LIMITE_300);

    assert v1.limitePorPessoa == v2.limitePorPessoa && v1.janela == v2.janela;
    assert v1.opcoes == v2.opcoes && v1.assinaladas == v2.assinaladas;
  }

  // Juntar as opções antes ou depois de definir a janela dá as mesmas assinaladas.
  method CenarioOrdemOpcoesEJanela()
  {
    // Ordem 1: janela e depois opções.
    var v1 := Contexto();
    var ok, fora := v1.DefinirJanela(13, 17);
    var l, f := v1.JuntarOpcao(VOO_6_MARCO);
    l, f := v1.JuntarOpcao(VOO_13_MARCO);

    // Ordem 2: opções e depois janela.
    var v2 := Contexto();
    l, f := v2.JuntarOpcao(VOO_6_MARCO);
    l, f := v2.JuntarOpcao(VOO_13_MARCO);
    ok, fora := v2.DefinirJanela(13, 17);

    assert v1.opcoes == v2.opcoes && v1.janela == v2.janela;
    assert v1.assinaladas == v2.assinaladas;   // ambas == ForaDasDatas() (invariante (3)) sobre o mesmo estado
  }

  method Main()
  {
    CenarioLimite();                  print "ok  passo principal: limite por pessoa\n";
    CenarioLimiteZero();              print "ok  negativo: limite de 0 € recusado\n";
    CenarioJanela();                  print "ok  passo principal: janela de datas\n";
    CenarioJanelaInvalida();          print "ok  negativo: janela ao contrário recusada\n";
    CenarioSemLimite();               print "ok  1a: sem limite, a oferta não é comparada\n";
    CenarioComLimiteCompara();        print "ok  1a (contraste): com limite, a oferta é comparada\n";
    CenarioMesInteiro();              print "ok  3a: mês inteiro, sem destino\n";
    CenarioJanelaDeUmDia();           print "ok  limite: janela de um só dia\n";
    CenarioDatasMudam();              print "ok  *a: as datas mudam e o voo de 6 fica fora\n";
    CenarioUmaDataForaEJanelaVolta(); print "ok  *a: uma data fora chega; voltar atrás tira o aviso\n";
    CenarioOrdemLimiteEJanela();      print "ok  ordem: limite e janela comutam\n";
    CenarioOrdemOpcoesEJanela();      print "ok  ordem: opções antes ou depois da janela\n";
  }
}

// =====================================================================================================
// 9. DEPOIS DO CÓDIGO (passo 7 do prompt do tutorial)
// =====================================================================================================
//
// (a) Pressupostos
//   - Um limite de 0 € não é um limite (requisito (i), «positivo»). Um pedido inválido é recusado (ok == false) e não
//     muda nada, em vez de ser uma pré-condição: assim o caso negativo pode ser executado.
//   - Os extremos da janela contam como dentro («de 13 a 17» inclui 13 e 17).
//   - Sem janela, nenhuma opção está fora (o mesmo princípio da garantia mínima sobre o limite).
//   - O aviso de *a lista todas as opções fora da nova janela, incluindo as que já estavam fora antes.
//   - A comparação com o limite é por opção (preço por pessoa da opção), como diz a garantia de sucesso do UC-01
//     («cada opção ... é comparada com eles»). A comparação do total é da F1 (UC-02 4b).
//   - Preços dos voos (98 €, 112 €) e o «Pacote caro» são inventados; do BDD vêm os 300 €, as datas e a ideia.
//   - Datas contadas a partir de 28 de fevereiro (dia N = N de março), só para os exemplos se lerem como o BDD.
//
// (b) O que a funcionalidade deixa ambíguo
//   - «Avisado de que o voo de 6 ficou fora»: só as que passaram de dentro para fora, ou todas as que estão fora?
//     Escolhemos todas (ver (a)). Se for «só as novas», o aviso é ForaDasDatas() - old(assinaladas).
//   - Se o organizador pode tirar o limite depois de o indicar (voltar a «depende do preço»). O UC não o diz; não há
//     método para isso.
//   - Se uma opção sem datas (p. ex. um seguro) está dentro ou fora. Aqui está dentro (não tem data fora).
//
// (c) O que o modelo deixa de fora, de propósito
//   - As condições do grupo e a conversa («depende do preço», «o Amigo B só pode a partir de 13»): são o gatilho,
//     acontecem fora do Roamly (nota 5 do UC-01).
//   - «O que não se dispensa» (nota 3 do UC-01) e a variante do agente (US-03, Release 3).
//   - O total por pessoa e o aviso de limite do total (F1, UC-02).
//   - Como se escolhe o destino: nenhum método daqui o muda.
// =====================================================================================================
