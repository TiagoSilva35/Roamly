// =====================================================================================================
// F1. Total por pessoa (UC-02: «Saber o total real por pessoa»)
// Roamly · Entrega 3 · Responsável: Gonçalo (G1) · Revisor: João
//
// Gerado com IA seguindo o tutorial «From BDD to Dafny» (RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf,
// nesta pasta) e as regras de AGENTS.md. Verificar com ./verify.sh (Dafny 4.11.0).
// Fontes: UC-02 em ../../2nd_submission/casos_de_uso/corrigidos/ e a funcionalidade BDD abaixo.
// =====================================================================================================
//
// -----------------------------------------------------------------------------------------------------
// 1. A FUNCIONALIDADE (texto integral de ../../2nd_submission/bdd/UC-02-know-the-real-total-per-person.feature)
// -----------------------------------------------------------------------------------------------------
//
// # language: pt
// @UC-02
// Funcionalidade: Saber o total real por pessoa
//   Como organizador(a) do grupo
//   Quero ver num só sítio quanto a viagem custa de facto a cada pessoa, já com os extras
//   Para saber se a viagem cabe no limite sem refazer as contas à mão
//
//   Contexto:
//     Dado que a viagem tem um voo e um alojamento guardados a partir das ligações das ofertas
//     E o grupo tem o organizador, o Amigo A e o Amigo B
//
//   @passo-principal @US-09 @SM.14
//   Cenário: As opções escolhidas cabem no limite por pessoa
//     Dado que a viagem tem o limite de 300 € por pessoa
//     E o voo, o alojamento e as atividades guardados somam 294 € por pessoa
//     Quando o organizador escolhe o voo, o alojamento e as atividades da viagem
//     Então o organizador vê, num só sítio, o total de 294 € por pessoa
//     E o organizador vê o preço de cada opção e os seus extras
//     E o organizador vê que a viagem cabe no limite de 300 € por pessoa
//     E a proposta mostra o total de 294 € por pessoa, pronto para ser partilhado com o grupo
//
//   @passo-principal @US-06
//   Cenário: O voo tem bagagem de porão
//     Dado que o site do voo indica a bagagem de porão a 34 € por pessoa
//     Quando o organizador escolhe esse voo
//     Então o total por pessoa já inclui os 34 € da bagagem de porão
//     E o organizador vê a bagagem de porão junto do preço do voo
//
//   @ext-2a @US-06 @FM.1 @SM.16 @CM.31
//   Cenário: O site não revela o preço dos extras
//     Dado que o site do voo não indica o preço da bagagem de porão
//     Quando o organizador escolhe esse voo
//     Então o voo conta no total por pessoa
//     E o total indica que os extras do voo estão por confirmar
//
//   @ext-4a @US-02
//   Cenário: A viagem ainda não tem limite por pessoa
//     Dado que o Amigo B respondeu «depende do preço»
//     E a viagem não tem limite por pessoa
//     E o voo, o alojamento e as atividades guardados somam 294 € por pessoa
//     Quando o organizador escolhe o voo, o alojamento e as atividades da viagem
//     Então o organizador vê, num só sítio, o total de 294 € por pessoa
//     E o organizador é lembrado de que não há limite com que comparar o total
//
//   @ext-4b @US-09
//   Cenário: O total por pessoa passa o limite
//     Dado que a viagem tem o limite de 300 € por pessoa
//     E o voo e o alojamento guardados somam 303 € por pessoa
//     Quando o organizador escolhe o voo e o alojamento da viagem
//     Então o organizador vê, num só sítio, o total de 303 € por pessoa
//     E o organizador é avisado de que o total passou o limite de 300 € por pessoa
//
//   @ext-*a @US-09
//   Cenário: O preço de um voo escolhido sobe
//     Dado que a viagem tem o limite de 300 € por pessoa
//     E as opções escolhidas têm um total de 294 € por pessoa
//     Quando o preço do voo sobe 19 € por pessoa
//     Então o organizador vê o novo total de 313 € por pessoa
//     E o organizador é avisado de que o total passou o limite de 300 € por pessoa
//
//   @ext-*b @US-10
//   Cenário: O organizador corta um item
//     Dado que as opções escolhidas têm um total de 322 € por pessoa
//     E incluem a visita à mina de sal, de 28 € por pessoa
//     Quando o organizador corta a visita à mina de sal
//     Então o organizador vê o novo total de 294 € por pessoa
//     E o organizador continua a ver a visita à mina de sal, marcada como cortada
//
//   @ext-*b @US-10
//   Cenário: O organizador repõe um item cortado
//     Dado que as opções escolhidas têm um total de 294 € por pessoa
//     E a visita à mina de sal, de 28 € por pessoa, está marcada como cortada
//     Quando o organizador repõe a visita à mina de sal
//     Então o organizador vê o novo total de 322 € por pessoa
//
//   @ext-*c @US-08
//   Cenário: O site do fornecedor de uma oferta escolhida deixa de poder ser lido
//     Dado que as opções escolhidas têm um total de 294 € por pessoa
//     Quando o site do fornecedor do voo deixa de poder ser lido
//     Então o total continua a ser de 294 € por pessoa, com o último preço conhecido do voo
//     E o organizador vê que o preço do voo pode estar desatualizado
//
// -----------------------------------------------------------------------------------------------------
// 2. MAPA: CADA PASSO GIVEN/WHEN/THEN -> ELEMENTO DAFNY QUE O REALIZA
//    (passos com a mesma redação em vários cenários aparecem uma só vez, como no BDD)
// -----------------------------------------------------------------------------------------------------
//
// Passo BDD                                                          | Elemento Dafny
// -------------------------------------------------------------------|---------------------------------------------
// Contexto: voo e alojamento guardados a partir das ligações         | AdicionarOpcao(o): a opção entra em `opcoes`
// Contexto: o grupo tem o organizador, o Amigo A e o Amigo B         | NÃO MODELADO: os valores já são por pessoa (9.c)
// Dado que a viagem tem o limite de 300 € por pessoa                 | new Proposta(ComLimite(30000))
// E o voo, o alojamento e as atividades guardados somam N €          | AdicionarOpcao(...) para cada opção
// Quando o organizador escolhe o voo, o alojamento e as atividades   | ConsultarTotal() / VerificarLimite()
// Então o organizador vê, num só sítio, o total de N € por pessoa    | ConsultarTotal(): total == TotalPorPessoa()
// E o organizador vê o preço de cada opção e os seus extras          | campos preco, extras de cada Opcao (assert)
// E o organizador vê que a viagem cabe no limite de 300 €            | VerificarLimite(): !aviso
// E a proposta mostra o total de 294 €, pronto para ser partilhado   | campo totalPorPessoa (Valid: == Soma(opcoes))
// Dado que o site do voo indica a bagagem de porão a 34 €            | Opcao(..., extras := 3400, ...)
// Quando o organizador escolhe esse voo                              | AdicionarOpcao(voo)
// Então o total por pessoa já inclui os 34 € da bagagem de porão     | ValorNoTotal = PrecoFinal = preco + extras
// E o organizador vê a bagagem de porão junto do preço do voo        | campo extras da opção (leitura)
// Dado que o site do voo não indica o preço da bagagem de porão      | Opcao(..., extrasPorConfirmar := true, ...)
// Então o voo conta no total por pessoa                              | AdicionarOpcao: total sobe o PrecoFinal do voo
// E o total indica que os extras do voo estão por confirmar          | ExtrasPorConfirmar() / AssinalarExtrasPorConfirmar()
// Dado que o Amigo B respondeu «depende do preço»                    | NÃO MODELADO: é contexto do UC-01 (9.c)
// E a viagem não tem limite por pessoa                               | new Proposta(SemLimite)
// E o organizador é lembrado de que não há limite com que comparar   | VerificarLimite(): semLimite && !aviso
// E o organizador é avisado de que o total passou o limite de 300 €  | VerificarLimite(): aviso <==> PassaLimite(...)
// Dado que as opções escolhidas têm um total de N € por pessoa       | totalPorPessoa == N (depois de AdicionarOpcao)
// Quando o preço do voo sobe 19 € por pessoa                         | MudarPreco(I_VOO, preco + 1900)
// Então o organizador vê o novo total de 313 € por pessoa            | MudarPreco: o total muda pela diferença
// E incluem a visita à mina de sal, de 28 € por pessoa               | AdicionarOpcao(mina)
// Quando o organizador corta a visita à mina de sal                  | CortarOpcao(I): ok
// Então o organizador vê o novo total de 294 € por pessoa            | CortarOpcao: total desce o PrecoFinal da mina
// E continua a ver a visita à mina de sal, marcada como cortada      | |opcoes| igual; opcoes[I].cortada
// E a visita à mina de sal ... está marcada como cortada             | opcoes[I].cortada == true
// Quando o organizador repõe a visita à mina de sal                  | ReporOpcao(I): ok
// Então o organizador vê o novo total de 322 € por pessoa            | ReporOpcao: total sobe o PrecoFinal da mina
// Quando o site do fornecedor do voo deixa de poder ser lido (*c)    | MarcarIlegivel(I_VOO)
// Então o total continua a ser de 294 €, com o último preço do voo   | MarcarIlegivel: total e preco inalterados
// E o organizador vê que o preço do voo pode estar desatualizado     | AssinalarDesatualizadas()
//
// -----------------------------------------------------------------------------------------------------
// 3. REQUISITOS DA TAREFA G1 (TODO.md, relatório §3.1) -> ELEMENTO DAFNY
// -----------------------------------------------------------------------------------------------------
// Passo 2 / garantia mínima: o total é a soma do preço e dos extras    | Soma, ValorNoTotal, PrecoFinal;
//   conhecidos das opções escolhidas e não cortadas; nenhum custo      |   Valid() (1): totalPorPessoa == Soma(opcoes);
//   conhecido fica fora do total                                       |   ConsultarTotal, RecalcularTotal; lema ValorNaSoma
// 2a: uma opção com extras por confirmar conta no total e fica         | ValorNoTotal não depende do sinal;
//   assinalada (não é omitida) [US-06]                                 |   ExtrasPorConfirmar(), AssinalarExtrasPorConfirmar
// 4, 4a, 4b: aviso de limite se e só se há limite e o total o passa     | PassaLimite; VerificarLimite (aviso, semLimite)
//   [US-02, US-09]                                                     |
// *a: mudar o preço ou os extras de uma opção muda o total             | MudarPreco, MudarExtras;
//   exatamente pela diferença [US-09]                                  |   lema SomaComItemTrocado
// *b: cortar tira exatamente o seu valor; o item continua na proposta  | CortarOpcao, ReporOpcao (ok: bool);
//   como cortado, com o motivo do corte; repor volta ao total          |   motivoCorte; CenarioCortarERepor
//   anterior [US-10]                                                   |
// *c: uma oferta que deixa de poder ser lida mantém o último preço     | desatualizada; MarcarIlegivel,
//   conhecido e fica assinalada como podendo estar desatualizada       |   Desatualizadas(),
//   [US-08]                                                            |   AssinalarDesatualizadas
//
// -----------------------------------------------------------------------------------------------------
// 4. INTERAÇÃO ENTRE CENÁRIOS
// -----------------------------------------------------------------------------------------------------
// - Estado partilhado: todos os cenários leem ou mudam a mesma Proposta (o modelo de dados central). Juntar opções
//   (passo 1), mudar um preço (*a) e cortar/repor (*b) mudam `opcoes` e `totalPorPessoa`; o limite (4, 4a, 4b) só é
//   lido. Todos têm de preservar Valid(), em particular «o total guardado é a soma das opções» (Valid (1)).
// - Sem ordem fixa: o UC-02 não diz se o organizador corta um item antes ou depois de um preço mudar (*a e *b podem
//   acontecer em qualquer passo). CenarioOrdemCorteEPreco executa as duas ordens e verifica que dão o mesmo total.
// - Conflito *a vs *b: mudar o preço de uma opção cortada. O preço fica guardado (o item continua visível), mas o
//   total não muda, porque uma opção cortada vale 0 (ValorNoTotal). Ao repô-la, entra com o preço novo.
// - *c vs *a: uma nova leitura com sucesso (MudarPreco, mesmo que o preço seja igual) retira o sinal de
//   desatualizada. A ordem importa para o sinal, mas não para o total (CenarioOrdemLeituraEPreco).
// - *c vs *b: uma opção cortada não é assinalada como desatualizada, porque não conta; o sinal fica guardado
//   e volta a aparecer se a opção for reposta (CenarioDesatualizadaCortada).
// - Conflito *b consigo mesmo: cortar uma opção já cortada, ou repor uma que não está cortada. São regras que o
//   utilizador pode quebrar: o método devolve ok == false e não muda nada (ver «Convenções»).
//
// Convenções: valores em cêntimos (nat), por pessoa; 294 € = 29400. Nomes do glossário da Entrega 2 (Proposta,
// Opção, Preço, Total por pessoa). Os nomes Soma, ValorNoTotal e TotalPorPessoa são os mesmos de DecisaoGrupo.dfy (F2),
// para as duas funcionalidades usarem a mesma regra do total. Regras que o utilizador pode quebrar (cortar o que já
// está cortado, repor o que não está) devolvem `ok: bool` e deixam o estado igual; condições que quem chama controla
// (um índice válido) são `requires`.
// =====================================================================================================

module TotalPorPessoa {

  // ---------------------------------------------------------------------------------------------------
  // Tipos do domínio
  // ---------------------------------------------------------------------------------------------------

  // Dinheiro em cêntimos, por pessoa. `nat` porque nenhum preço é negativo e evita arredondamentos de `real`.
  type Cents = nat

  // Os três tipos de Opção do glossário. Só serve para leitura; nenhuma regra depende do tipo.
  datatype TipoOpcao = Voo | Alojamento | Atividade

  // Uma opção da proposta (glossário: «Opção»), lida a partir da ligação da oferta.
  // - preco: preço base por pessoa;
  // - extras: extras conhecidos por pessoa, p. ex. a bagagem de porão (US-06);
  // - extrasPorConfirmar: o site não revela o preço dos extras (2a); é um sinal, não um valor;
  // - cortada: o organizador cortou a opção (US-10). Cortar não apaga: a opção fica «riscada mas visível»;
  // - motivoCorte: porque foi cortada, para o grupo ver o que saiu e porquê (US-10); "" se não há motivo;
  // - desatualizada: a oferta deixou de poder ser lida (*c); o preço guardado é o último conhecido.
  datatype Opcao = Opcao(nome: string, tipo: TipoOpcao, preco: Cents, extras: Cents,
                         extrasPorConfirmar: bool, cortada: bool, motivoCorte: string, desatualizada: bool)

  // Limite por pessoa (glossário: «Orçamento»). Pode ainda não estar definido (4a, UC-01 1a).
  datatype Limite = SemLimite | ComLimite(valor: Cents)

  // ---------------------------------------------------------------------------------------------------
  // Regras de negócio com nome (usadas pela especificação e pela implementação, para não divergirem)
  // ---------------------------------------------------------------------------------------------------

  // Preço final de uma opção (glossário «Preço»): preço base mais extras conhecidos.
  // BDD: «Então o total por pessoa já inclui os 34 € da bagagem de porão».
  function PrecoFinal(o: Opcao): Cents
  {
    o.preco + o.extras
  }

  // Quanto uma opção soma ao total: o preço final, ou 0 se foi cortada (US-10: cortar tira o valor do total, mas não
  // tira a opção da proposta). Não depende de `extrasPorConfirmar`: uma opção com extras por confirmar conta (2a).
  // Mesmo nome e mesma ideia que em DecisaoGrupo.dfy (F2).
  function ValorNoTotal(o: Opcao): Cents
  {
    if o.cortada then 0 else PrecoFinal(o)
  }

  // Total por pessoa (glossário): soma do valor de todas as opções. Definido a partir do fim da sequência, como em
  // DecisaoGrupo.dfy, porque é assim que AdicionarOpcao a faz crescer (acrescenta no fim).
  function Soma(s: seq<Opcao>): Cents
    decreases |s|
  {
    if |s| == 0 then 0 else Soma(s[..|s|-1]) + ValorNoTotal(s[|s|-1])
  }

  // 4, 4a, 4b: o total passa o limite se e só se há limite e o total é maior do que ele. Um total igual ao limite
  // cabe (294 € e 300 € cabem; 303 € não).
  predicate PassaLimite(total: Cents, limite: Limite)
  {
    limite.ComLimite? && total > limite.valor
  }

  // Um limite, quando existe, é positivo (UC-01: «o limite por pessoa, quando existe, é positivo»).
  predicate LimiteValido(limite: Limite)
  {
    limite.ComLimite? ==> limite.valor > 0
  }

  // ---------------------------------------------------------------------------------------------------
  // Lemas sobre a soma (o verificador precisa deles: Soma é recursiva)
  // ---------------------------------------------------------------------------------------------------

  // Acrescentar uma opção no fim soma exatamente o seu valor. Usado por AdicionarOpcao (passo 1).
  lemma SomaAcrescentar(s: seq<Opcao>, o: Opcao)
    ensures Soma(s + [o]) == Soma(s) + ValorNoTotal(o)
  {
    // Sem isto o Dafny não vê que o prefixo de s + [o] é s.
    assert (s + [o])[..|s + [o]|-1] == s;
  }

  // Trocar a opção i muda a soma exatamente pela diferença entre o valor novo e o antigo. Escrito com somas dos dois
  // lados para não haver subtração de `nat`. Usado por MudarPreco (*a), CortarOpcao e ReporOpcao (*b).
  lemma SomaComItemTrocado(s: seq<Opcao>, i: nat, novo: Opcao)
    requires i < |s|
    ensures Soma(s[i := novo]) + ValorNoTotal(s[i]) == Soma(s) + ValorNoTotal(novo)
    decreases |s|
  {
    if i == |s| - 1 {
      // A opção trocada é a última: o prefixo é o mesmo nas duas sequências.
      assert s[i := novo][..|s|-1] == s[..|s|-1];
    } else {
      // A opção trocada está no prefixo: aplicar o lema ao prefixo (hipótese de indução).
      assert s[i := novo][..|s|-1] == s[..|s|-1][i := novo];
      SomaComItemTrocado(s[..|s|-1], i, novo);
    }
  }

  // Garantia mínima: «nenhum custo conhecido fica fora do total». O valor de cada opção está contido na soma.
  lemma ValorNaSoma(s: seq<Opcao>, i: nat)
    requires i < |s|
    ensures ValorNoTotal(s[i]) <= Soma(s)
    decreases |s|
  {
    if i < |s| - 1 {
      ValorNaSoma(s[..|s|-1], i);
    }
  }

  // ---------------------------------------------------------------------------------------------------
  // O estado: uma só classe com as opções escolhidas, o limite e o total (o modelo de dados central)
  // ---------------------------------------------------------------------------------------------------

  class Proposta {
    // As opções escolhidas, pela ordem em que foram guardadas. As cortadas continuam aqui (*b).
    var opcoes: seq<Opcao>
    // O limite por pessoa da viagem (vem do UC-01; aqui só é lido).
    const limite: Limite
    // O total por pessoa que a proposta mostra (passo 5: «o total fica na proposta, atualizado»).
    var totalPorPessoa: Cents

    // -------------------------------------------------------------------------------------------------
    // Invariante de classe. Todos os métodos o assumem (requires) e o restabelecem (ensures).
    // -------------------------------------------------------------------------------------------------
    ghost predicate Valid()
      reads this
    {
      // (1) O total que a proposta mostra é sempre a soma das opções: nunca fica desatualizado (*a: «atualiza
      //     sozinho o total») e nenhum custo conhecido fica de fora (garantia mínima).
      totalPorPessoa == Soma(opcoes)
      // (2) O limite, quando existe, é positivo.
      && LimiteValido(limite)
    }

    // Total por pessoa da proposta atual (definição usada nos contratos).
    function TotalPorPessoa(): Cents
      reads this
    {
      Soma(opcoes)
    }

    // 2a: as opções que contam para o total mas têm extras por confirmar. Uma opção cortada não conta, por isso não
    // é assinalada.
    function ExtrasPorConfirmar(): set<nat>
      reads this
    {
      set i | 0 <= i < |opcoes| && !opcoes[i].cortada && opcoes[i].extrasPorConfirmar
    }

    // *c: as opções que contam para o total mas cujo preço pode estar desatualizado.
    function Desatualizadas(): set<nat>
      reads this
    {
      set i | 0 <= i < |opcoes| && !opcoes[i].cortada && opcoes[i].desatualizada
    }

    // Nova proposta, ainda sem opções, com o limite da viagem.
    // `requires` e não `ok: bool`: o limite que o utilizador escreve (p. ex. 0 €) é validado no UC-01 (F3);
    // aqui só chega um limite já aceite.
    constructor (lim: Limite)
      requires LimiteValido(lim)
      ensures Valid()
      ensures opcoes == [] && limite == lim && totalPorPessoa == 0
    {
      opcoes := [];
      limite := lim;
      totalPorPessoa := 0;
    }

    // -------------------------------------------------------------------------------------------------
    // Passo 1 / Contexto: «o voo, o alojamento e as atividades guardados a partir das ligações das ofertas»
    // -------------------------------------------------------------------------------------------------
    method AdicionarOpcao(o: Opcao)
      requires Valid()
      modifies this
      ensures Valid()
      ensures opcoes == old(opcoes) + [o]
      // A opção soma exatamente o seu valor ao total (com extras; com extras por confirmar também conta, 2a).
      ensures totalPorPessoa == old(totalPorPessoa) + ValorNoTotal(o)
    {
      SomaAcrescentar(opcoes, o);
      opcoes := opcoes + [o];
      totalPorPessoa := totalPorPessoa + ValorNoTotal(o);
    }

    // -------------------------------------------------------------------------------------------------
    // Passos 2 e 3: «Então o organizador vê, num só sítio, o total de N € por pessoa»
    // -------------------------------------------------------------------------------------------------
    method ConsultarTotal() returns (total: Cents)
      requires Valid()
      ensures total == TotalPorPessoa()
      // Garantia mínima: nenhuma opção que conta fica fora do total.
      ensures forall i :: 0 <= i < |opcoes| && !opcoes[i].cortada ==> PrecoFinal(opcoes[i]) <= total
    {
      total := totalPorPessoa;
      forall i | 0 <= i < |opcoes| && !opcoes[i].cortada
        ensures PrecoFinal(opcoes[i]) <= total
      {
        ValorNaSoma(opcoes, i);
      }
    }

    // Recalcula o total de raiz, percorrendo as opções. Serve para confirmar, em execução, que o total guardado é o
    // da soma (Valid (1)); o verificador prova que dá sempre o mesmo que ConsultarTotal().
    method RecalcularTotal() returns (total: Cents)
      requires Valid()
      ensures total == TotalPorPessoa() && total == totalPorPessoa
    {
      total := 0;
      var k := 0;
      while k < |opcoes|
        // O verificador precisa deste invariante: `total` é a soma do prefixo já percorrido.
        invariant 0 <= k <= |opcoes|
        invariant total == Soma(opcoes[..k])
      {
        // Liga Soma(opcoes[..k+1]) à definição de Soma (que tira o último elemento).
        assert opcoes[..k+1][..k] == opcoes[..k];
        total := total + ValorNoTotal(opcoes[k]);
        k := k + 1;
      }
      assert opcoes[..|opcoes|] == opcoes;
    }

    // -------------------------------------------------------------------------------------------------
    // 4, 4a, 4b: comparar o total com o limite
    // «vê que a viagem cabe no limite» / «é lembrado de que não há limite» / «é avisado de que passou o limite»
    // -------------------------------------------------------------------------------------------------
    method VerificarLimite() returns (aviso: bool, semLimite: bool)
      requires Valid()
      ensures aviso <==> PassaLimite(TotalPorPessoa(), limite)   // 4b e passo 4
      ensures semLimite <==> limite.SemLimite?                    // 4a: lembrar que não há limite
      ensures semLimite ==> !aviso                                // sem limite nunca há aviso de limite
    {
      semLimite := limite.SemLimite?;
      aviso := limite.ComLimite? && totalPorPessoa > limite.valor;
    }

    // -------------------------------------------------------------------------------------------------
    // 2a: «E o total indica que os extras do voo estão por confirmar»
    // -------------------------------------------------------------------------------------------------
    method AssinalarExtrasPorConfirmar() returns (assinaladas: set<nat>)
      requires Valid()
      ensures assinaladas == ExtrasPorConfirmar()
    {
      assinaladas := {};
      var k := 0;
      while k < |opcoes|
        // As posições já vistas que cumprem a regra estão todas no conjunto, e só essas.
        invariant 0 <= k <= |opcoes|
        invariant assinaladas == set i | 0 <= i < k && !opcoes[i].cortada && opcoes[i].extrasPorConfirmar
      {
        if !opcoes[k].cortada && opcoes[k].extrasPorConfirmar {
          assinaladas := assinaladas + {k};
        }
        k := k + 1;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // *a: «Quando o preço do voo sobe 19 € por pessoa / Então vê o novo total de 313 €»
    // -------------------------------------------------------------------------------------------------
    method MudarPreco(i: nat, novoPreco: Cents)
      requires Valid() && i < |opcoes|
      modifies this
      ensures Valid()
      // Só muda o preço base dessa opção e retira o sinal de desatualizada (o preço acabou de ser lido);
      // o resto da proposta fica igual.
      ensures opcoes == old(opcoes)[i := old(opcoes)[i].(preco := novoPreco, desatualizada := false)]
      // O total muda exatamente pela diferença (escrito sem subtração de nat).
      ensures totalPorPessoa + ValorNoTotal(old(opcoes)[i])
              == old(totalPorPessoa) + ValorNoTotal(opcoes[i])
      // Uma opção cortada não conta: mudar o seu preço não muda o total (conflito *a vs *b, ver cabeçalho 4).
      ensures old(opcoes)[i].cortada ==> totalPorPessoa == old(totalPorPessoa)
    {
      var nova := opcoes[i].(preco := novoPreco, desatualizada := false);
      // Guardar o valor antigo antes de trocar: `old(...)` não pode ser usado em código executável.
      var valorAntigo := ValorNoTotal(opcoes[i]);
      SomaComItemTrocado(opcoes, i, nova);
      opcoes := opcoes[i := nova];
      totalPorPessoa := totalPorPessoa - valorAntigo + ValorNoTotal(nova);
    }

    // -------------------------------------------------------------------------------------------------
    // *a e 2a: os extras de uma opção mudam, ou o preço dos extras por confirmar fica a saber-se.
    // -------------------------------------------------------------------------------------------------
    method MudarExtras(i: nat, novosExtras: Cents)
      requires Valid() && i < |opcoes|
      modifies this
      ensures Valid()
      // Só mudam os extras dessa opção, que deixam de estar por confirmar.
      ensures opcoes == old(opcoes)[i := old(opcoes)[i].(extras := novosExtras, extrasPorConfirmar := false)]
      // O total muda exatamente pela diferença.
      ensures totalPorPessoa + ValorNoTotal(old(opcoes)[i])
              == old(totalPorPessoa) + ValorNoTotal(opcoes[i])
    {
      var nova := opcoes[i].(extras := novosExtras, extrasPorConfirmar := false);
      var valorAntigo := ValorNoTotal(opcoes[i]);
      SomaComItemTrocado(opcoes, i, nova);
      opcoes := opcoes[i := nova];
      totalPorPessoa := totalPorPessoa - valorAntigo + ValorNoTotal(nova);
    }

    // -------------------------------------------------------------------------------------------------
    // *c: «Quando o site do fornecedor do voo deixa de poder ser lido
    //      Então o total continua a ser de 294 €, com o último preço conhecido do voo»
    // Detetar a falha é do sistema externo; aqui fica o que o Roamly faz depois de a detetar.
    // -------------------------------------------------------------------------------------------------
    method MarcarIlegivel(i: nat)
      requires Valid() && i < |opcoes|
      modifies this
      ensures Valid()
      // Só muda o sinal: o preço e os extras ficam com o último valor conhecido.
      ensures opcoes == old(opcoes)[i := old(opcoes)[i].(desatualizada := true)]
      ensures totalPorPessoa == old(totalPorPessoa)
    {
      var nova := opcoes[i].(desatualizada := true);
      SomaComItemTrocado(opcoes, i, nova);
      opcoes := opcoes[i := nova];
    }

    // *c: «E o organizador vê que o preço do voo pode estar desatualizado»
    method AssinalarDesatualizadas() returns (assinaladas: set<nat>)
      requires Valid()
      ensures assinaladas == Desatualizadas()
    {
      assinaladas := {};
      var k := 0;
      while k < |opcoes|
        // As posições já vistas que cumprem a regra estão todas no conjunto, e só essas.
        invariant 0 <= k <= |opcoes|
        invariant assinaladas == set i | 0 <= i < k && !opcoes[i].cortada && opcoes[i].desatualizada
      {
        if !opcoes[k].cortada && opcoes[k].desatualizada {
          assinaladas := assinaladas + {k};
        }
        k := k + 1;
      }
    }

    // -------------------------------------------------------------------------------------------------
    // *b: «Quando o organizador corta a visita à mina de sal / Então vê o novo total de 294 €
    //      E continua a ver a visita à mina de sal, marcada como cortada»
    // Cortar uma opção já cortada é uma regra que o utilizador pode quebrar: ok == false e nada muda.
    // -------------------------------------------------------------------------------------------------
    method CortarOpcao(i: nat, motivo: string) returns (ok: bool)
      requires Valid() && i < |opcoes|
      modifies this
      ensures Valid()
      ensures ok <==> !old(opcoes)[i].cortada
      // A opção não sai da proposta (nada é apagado).
      ensures |opcoes| == |old(opcoes)|
      // Se correu bem: a opção fica marcada como cortada, com o motivo, e o total desce exatamente o seu preço final.
      ensures ok ==> opcoes == old(opcoes)[i := old(opcoes)[i].(cortada := true, motivoCorte := motivo)]
      ensures ok ==> totalPorPessoa + PrecoFinal(old(opcoes)[i]) == old(totalPorPessoa)
      // Se não: nada muda.
      ensures !ok ==> opcoes == old(opcoes) && totalPorPessoa == old(totalPorPessoa)
    {
      if opcoes[i].cortada {
        ok := false;
        return;
      }
      var nova := opcoes[i].(cortada := true, motivoCorte := motivo);
      SomaComItemTrocado(opcoes, i, nova);
      opcoes := opcoes[i := nova];
      totalPorPessoa := totalPorPessoa - PrecoFinal(nova);
      ok := true;
    }

    // -------------------------------------------------------------------------------------------------
    // *b: «Quando o organizador repõe a visita à mina de sal / Então vê o novo total de 322 €»
    // Repor uma opção que não está cortada é uma regra que o utilizador pode quebrar: ok == false e nada muda.
    // -------------------------------------------------------------------------------------------------
    method ReporOpcao(i: nat) returns (ok: bool)
      requires Valid() && i < |opcoes|
      modifies this
      ensures Valid()
      ensures ok <==> old(opcoes)[i].cortada
      ensures |opcoes| == |old(opcoes)|
      // Repor também apaga o motivo do corte.
      ensures ok ==> opcoes == old(opcoes)[i := old(opcoes)[i].(cortada := false, motivoCorte := "")]
      ensures ok ==> totalPorPessoa == old(totalPorPessoa) + PrecoFinal(old(opcoes)[i])
      ensures !ok ==> opcoes == old(opcoes) && totalPorPessoa == old(totalPorPessoa)
    {
      if !opcoes[i].cortada {
        ok := false;
        return;
      }
      var nova := opcoes[i].(cortada := false, motivoCorte := "");
      SomaComItemTrocado(opcoes, i, nova);
      opcoes := opcoes[i := nova];
      totalPorPessoa := totalPorPessoa + PrecoFinal(nova);
      ok := true;
    }
  }

  // =====================================================================================================
  // CENÁRIOS EXECUTÁVEIS: um método por cenário, escrito como Dado/Quando/Então, cada «Então» com um assert.
  // Cada cenário positivo tem ao lado um negativo ou de limite. O Main corre todos.
  // =====================================================================================================

  // O limite do BDD: 300 € por pessoa.
  const LIMITE_300: Cents := 30000

  // Opções de exemplo. Pressuposto: o BDD só fixa os totais (294 €, 303 €, 313 €, 322 €), a bagagem (34 €) e a mina
  // (28 €); a divisão por opções é ilustrativa (ver 9.a). 174 € + 96 € + 24 € = 294 €; com a mina, 322 €.
  const VOO: Opcao := Opcao("Voo Porto-Cracóvia", Voo, 14000, 3400, false, false, "", false)             // 140 € + bagagem 34 €
  const ALOJAMENTO: Opcao := Opcao("Quarto privado, 4 noites", Alojamento, 9600, 0, false, false, "", false) // 24 €/noite x 4
  const VISITA_GUIADA: Opcao := Opcao("Visita guiada ao centro", Atividade, 2400, 0, false, false, "", false)
  const MINA: Opcao := Opcao("Visita à mina de sal", Atividade, 2800, 0, false, false, "", false)          // 28 € (UE12)

  // O motivo do corte dado na entrevista (UE12).
  const MOTIVO_MINA: string := "isto é para turistas"

  // Índices das opções, pela ordem em que são guardadas nos cenários.
  const I_VOO: nat := 0
  const I_MINA: nat := 3

  // Contexto comum: «o voo, o alojamento e as atividades guardados somam 294 € por pessoa».
  method TresOpcoes(lim: Limite) returns (p: Proposta)
    requires LimiteValido(lim)
    ensures fresh(p) && p.Valid()
    ensures p.limite == lim
    ensures p.opcoes == [VOO, ALOJAMENTO, VISITA_GUIADA]
    ensures p.totalPorPessoa == 29400
  {
    p := new Proposta(lim);
    p.AdicionarOpcao(VOO);
    p.AdicionarOpcao(ALOJAMENTO);
    p.AdicionarOpcao(VISITA_GUIADA);
  }

  // ---------- Passo principal ----------

  // Cenário: As opções escolhidas cabem no limite por pessoa
  method CenarioCabemNoLimite()
  {
    // Dado que a viagem tem o limite de 300 € por pessoa
    // E o voo, o alojamento e as atividades guardados somam 294 € por pessoa
    var p := TresOpcoes(ComLimite(LIMITE_300));
    // Quando o organizador escolhe o voo, o alojamento e as atividades da viagem
    var total := p.ConsultarTotal();
    var aviso, semLimite := p.VerificarLimite();
    // Então o organizador vê, num só sítio, o total de 294 € por pessoa
    assert total == 29400;
    // E o organizador vê o preço de cada opção e os seus extras
    assert p.opcoes[0].preco == 14000 && p.opcoes[0].extras == 3400;
    assert p.opcoes[1].preco == 9600 && p.opcoes[1].extras == 0;
    assert p.opcoes[2].preco == 2400 && p.opcoes[2].extras == 0;
    // E o organizador vê que a viagem cabe no limite de 300 € por pessoa
    assert !aviso && !semLimite;
    // E a proposta mostra o total de 294 € por pessoa
    assert p.totalPorPessoa == 29400;
  }

  // Limite: um total exatamente igual ao limite cabe (não há aviso).
  method CenarioTotalIgualAoLimite()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    p.AdicionarOpcao(Opcao("Pacote", Voo, 30000, 0, false, false, "", false));
    var aviso, semLimite := p.VerificarLimite();
    assert p.totalPorPessoa == 30000 && !aviso;
  }

  // Cenário: O voo tem bagagem de porão
  method CenarioBagagemDePorao()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    // Dado que o site do voo indica a bagagem de porão a 34 € por pessoa
    assert VOO.extras == 3400;
    // Quando o organizador escolhe esse voo
    p.AdicionarOpcao(VOO);
    // Então o total por pessoa já inclui os 34 € da bagagem de porão
    assert p.totalPorPessoa == 14000 + 3400;
    // E o organizador vê a bagagem de porão junto do preço do voo
    assert p.opcoes[I_VOO].preco == 14000 && p.opcoes[I_VOO].extras == 3400;
  }

  // Negativo: um voo sem extras soma só o preço base.
  method CenarioVooSemExtras()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    p.AdicionarOpcao(VOO.(extras := 0));
    assert p.totalPorPessoa == 14000;
  }

  // ---------- 2a ----------

  // Cenário: O site não revela o preço dos extras
  method CenarioExtrasPorConfirmar()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    // Dado que o site do voo não indica o preço da bagagem de porão
    var vooSemPreco := VOO.(extras := 0, extrasPorConfirmar := true);
    // Quando o organizador escolhe esse voo
    p.AdicionarOpcao(vooSemPreco);
    // Então o voo conta no total por pessoa
    assert p.totalPorPessoa == 14000;
    // E o total indica que os extras do voo estão por confirmar
    var assinaladas := p.AssinalarExtrasPorConfirmar();
    assert assinaladas == {I_VOO};
  }

  // Negativo: uma opção cortada não é assinalada, porque não conta no total.
  method CenarioCortadaNaoEAssinalada()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    p.AdicionarOpcao(VOO.(extras := 0, extrasPorConfirmar := true));
    var ok := p.CortarOpcao(I_VOO, "outro voo");
    assert ok;
    var assinaladas := p.AssinalarExtrasPorConfirmar();
    assert assinaladas == {};
  }

  // ---------- 4a ----------

  // Cenário: A viagem ainda não tem limite por pessoa
  method CenarioSemLimite()
  {
    // Dado que o Amigo B respondeu «depende do preço»   (contexto do UC-01, não é estado aqui)
    // E a viagem não tem limite por pessoa
    // E o voo, o alojamento e as atividades guardados somam 294 € por pessoa
    var p := TresOpcoes(SemLimite);
    // Quando o organizador escolhe o voo, o alojamento e as atividades da viagem
    var total := p.ConsultarTotal();
    var aviso, semLimite := p.VerificarLimite();
    // Então o organizador vê, num só sítio, o total de 294 € por pessoa
    assert total == 29400;
    // E o organizador é lembrado de que não há limite com que comparar o total
    assert semLimite && !aviso;
  }

  // ---------- 4b ----------

  // Cenário: O total por pessoa passa o limite
  method CenarioPassaOLimite()
  {
    // Dado que a viagem tem o limite de 300 € por pessoa
    var p := new Proposta(ComLimite(LIMITE_300));
    // E o voo e o alojamento guardados somam 303 € por pessoa   (pressuposto: 207 € + 96 €)
    p.AdicionarOpcao(VOO.(preco := 17300));
    p.AdicionarOpcao(ALOJAMENTO);
    // Quando o organizador escolhe o voo e o alojamento da viagem
    var total := p.ConsultarTotal();
    var aviso, semLimite := p.VerificarLimite();
    // Então o organizador vê, num só sítio, o total de 303 € por pessoa
    assert total == 30300;
    // E o organizador é avisado de que o total passou o limite de 300 € por pessoa
    assert aviso && !semLimite;
  }

  // ---------- *a ----------

  // Cenário: O preço de um voo escolhido sobe
  method CenarioPrecoSobe()
  {
    // Dado que a viagem tem o limite de 300 € por pessoa
    // E as opções escolhidas têm um total de 294 € por pessoa
    var p := TresOpcoes(ComLimite(LIMITE_300));
    // Quando o preço do voo sobe 19 € por pessoa
    p.MudarPreco(I_VOO, VOO.preco + 1900);
    // Então o organizador vê o novo total de 313 € por pessoa
    assert p.totalPorPessoa == 31300;
    // E o organizador é avisado de que o total passou o limite de 300 € por pessoa
    var aviso, semLimite := p.VerificarLimite();
    assert aviso;
  }

  // Negativo: subir o preço de uma opção cortada não muda o total.
  method CenarioPrecoSobeEmOpcaoCortada()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA);
    var ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    assert ok && p.totalPorPessoa == 29400;
    p.MudarPreco(I_MINA, MINA.preco + 1000);
    assert p.totalPorPessoa == 29400;
  }

  // ---------- *b ----------

  // Cenário: O organizador corta um item
  method CenarioCortarItem()
  {
    // Dado que as opções escolhidas têm um total de 322 € por pessoa
    // E incluem a visita à mina de sal, de 28 € por pessoa
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA);
    assert p.totalPorPessoa == 32200;
    // Quando o organizador corta a visita à mina de sal
    var ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    // Então o organizador vê o novo total de 294 € por pessoa
    assert ok && p.totalPorPessoa == 29400;
    // E o organizador continua a ver a visita à mina de sal, marcada como cortada
    assert |p.opcoes| == 4 && p.opcoes[I_MINA].nome == MINA.nome && p.opcoes[I_MINA].cortada;
    assert p.opcoes[I_MINA].motivoCorte == MOTIVO_MINA;
  }

  // Negativo: cortar uma opção já cortada é recusado e não muda nada.
  method CenarioCortarDuasVezes()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA);
    var ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    assert !ok && p.totalPorPessoa == 29400;
  }

  // Cenário: O organizador repõe um item cortado
  method CenarioReporItem()
  {
    // Dado que as opções escolhidas têm um total de 294 € por pessoa
    // E a visita à mina de sal, de 28 € por pessoa, está marcada como cortada
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA.(cortada := true));
    assert p.totalPorPessoa == 29400 && p.opcoes[I_MINA].cortada;
    // Quando o organizador repõe a visita à mina de sal
    var ok := p.ReporOpcao(I_MINA);
    // Então o organizador vê o novo total de 322 € por pessoa
    assert ok && p.totalPorPessoa == 32200;
  }

  // Negativo: repor uma opção que não está cortada é recusado e não muda nada.
  method CenarioReporNaoCortada()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    var ok := p.ReporOpcao(I_VOO);
    assert !ok && p.totalPorPessoa == 29400;
  }

  // *b, garantia: cortar e repor volta ao total anterior (322 € -> 294 € -> 322 €).
  method CenarioCortarERepor()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA);
    var antes := p.totalPorPessoa;
    var opcoesAntes := p.opcoes;
    var ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    ok := p.ReporOpcao(I_MINA);
    assert ok && p.totalPorPessoa == antes;
    assert p.opcoes == opcoesAntes;
  }

  // Interação *a com *b, sem ordem fixa: cortar e depois mudar o preço, ou o contrário, dá o mesmo total.
  method CenarioOrdemCorteEPreco()
  {
    var p1 := TresOpcoes(ComLimite(LIMITE_300));
    p1.AdicionarOpcao(MINA);
    var ok1 := p1.CortarOpcao(I_MINA, MOTIVO_MINA);
    p1.MudarPreco(I_VOO, VOO.preco + 1900);

    var p2 := TresOpcoes(ComLimite(LIMITE_300));
    p2.AdicionarOpcao(MINA);
    p2.MudarPreco(I_VOO, VOO.preco + 1900);
    var ok2 := p2.CortarOpcao(I_MINA, MOTIVO_MINA);

    assert ok1 && ok2;
    assert p1.totalPorPessoa == p2.totalPorPessoa == 31300;
  }

  // ---------- 2a / *a: extras ----------

  // Os extras por confirmar passam a ser conhecidos: entram no total e deixam de estar assinalados.
  // {:isolate_assertions}: o verificador prova cada assert em separado. Juntos, esgota o limite de 30 s.
  method {:isolate_assertions} CenarioConfirmarExtras()
  {
    var p := new Proposta(ComLimite(LIMITE_300));
    p.AdicionarOpcao(VOO.(extras := 0, extrasPorConfirmar := true));
    p.MudarExtras(I_VOO, 3400);
    assert p.totalPorPessoa == 17400;
    var assinaladas := p.AssinalarExtrasPorConfirmar();
    assert assinaladas == {};
  }

  // ---------- *c ----------

  // Cenário: O site do fornecedor de uma oferta escolhida deixa de poder ser lido
  method CenarioSiteIlegivel()
  {
    // Dado que as opções escolhidas têm um total de 294 € por pessoa
    var p := TresOpcoes(ComLimite(LIMITE_300));
    // Quando o site do fornecedor do voo deixa de poder ser lido
    p.MarcarIlegivel(I_VOO);
    // Então o total continua a ser de 294 € por pessoa, com o último preço conhecido do voo
    assert p.totalPorPessoa == 29400 && p.opcoes[I_VOO].preco == VOO.preco;
    // E o organizador vê que o preço do voo pode estar desatualizado
    var assinaladas := p.AssinalarDesatualizadas();
    assert assinaladas == {I_VOO};
  }

  // Negativo: com todos os sites legíveis, nada é assinalado.
  method CenarioSitesLegiveis()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    var assinaladas := p.AssinalarDesatualizadas();
    assert assinaladas == {};
  }

  // *c com *b: uma opção cortada não é assinalada; ao repô-la, o sinal volta a aparecer.
  method CenarioDesatualizadaCortada()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.MarcarIlegivel(I_VOO);
    var ok := p.CortarOpcao(I_VOO, "outro voo");
    var assinaladas := p.AssinalarDesatualizadas();
    assert ok && assinaladas == {};
    ok := p.ReporOpcao(I_VOO);
    assinaladas := p.AssinalarDesatualizadas();
    assert ok && assinaladas == {I_VOO};
  }

  // *c com *a, nas duas ordens: o total é o mesmo; o sinal só fica se a falha for depois da última leitura.
  method CenarioOrdemLeituraEPreco()
  {
    var p1 := TresOpcoes(ComLimite(LIMITE_300));
    p1.MarcarIlegivel(I_VOO);
    p1.MudarPreco(I_VOO, VOO.preco + 1900);
    var s1 := p1.AssinalarDesatualizadas();

    var p2 := TresOpcoes(ComLimite(LIMITE_300));
    p2.MudarPreco(I_VOO, VOO.preco + 1900);
    p2.MarcarIlegivel(I_VOO);
    var s2 := p2.AssinalarDesatualizadas();

    assert p1.totalPorPessoa == p2.totalPorPessoa == 31300;
    assert s1 == {} && s2 == {I_VOO};
  }

  // Confirma em execução que o total guardado é o recalculado de raiz (Valid (1)).
  method CenarioRecalcular()
  {
    var p := TresOpcoes(ComLimite(LIMITE_300));
    p.AdicionarOpcao(MINA);
    var ok := p.CortarOpcao(I_MINA, MOTIVO_MINA);
    var t := p.RecalcularTotal();
    assert t == 29400;
  }

  method Main()
  {
    CenarioCabemNoLimite();            print "ok  passo principal: as opções cabem no limite\n";
    CenarioTotalIgualAoLimite();       print "ok  limite: um total igual ao limite cabe\n";
    CenarioBagagemDePorao();           print "ok  passo principal: o voo tem bagagem de porão\n";
    CenarioVooSemExtras();             print "ok  negativo: voo sem extras soma só o preço base\n";
    CenarioExtrasPorConfirmar();       print "ok  2a: o site não revela o preço dos extras\n";
    CenarioCortadaNaoEAssinalada();    print "ok  negativo: uma opção cortada não é assinalada\n";
    CenarioSemLimite();                print "ok  4a: a viagem ainda não tem limite\n";
    CenarioPassaOLimite();             print "ok  4b: o total passa o limite\n";
    CenarioPrecoSobe();                print "ok  *a: o preço do voo sobe\n";
    CenarioPrecoSobeEmOpcaoCortada();  print "ok  negativo: subir o preço de uma opção cortada\n";
    CenarioCortarItem();               print "ok  *b: o organizador corta um item\n";
    CenarioCortarDuasVezes();          print "ok  negativo: cortar duas vezes é recusado\n";
    CenarioReporItem();                print "ok  *b: o organizador repõe um item\n";
    CenarioReporNaoCortada();          print "ok  negativo: repor uma opção não cortada é recusado\n";
    CenarioCortarERepor();             print "ok  *b: cortar e repor volta ao total anterior\n";
    CenarioOrdemCorteEPreco();         print "ok  *a/*b: a ordem do corte e da subida não importa\n";
    CenarioRecalcular();               print "ok  passo 2: o total guardado é o recalculado\n";
    CenarioConfirmarExtras();          print "ok  2a/*a: os extras por confirmar passam a ser conhecidos\n";
    CenarioSiteIlegivel();             print "ok  *c: o site do fornecedor deixa de poder ser lido\n";
    CenarioSitesLegiveis();            print "ok  negativo: sites legíveis, nada assinalado\n";
    CenarioDesatualizadaCortada();     print "ok  *c/*b: opção cortada não é assinalada\n";
    CenarioOrdemLeituraEPreco();       print "ok  *c/*a: as duas ordens\n";
  }
}

// =====================================================================================================
// 9. DEPOIS DO CÓDIGO (passo 7 do prompt do tutorial)
// =====================================================================================================
//
// (a) Pressupostos
//   - Os valores das opções são por pessoa: o «total por pessoa» é a soma direta, sem dividir pelo grupo.
//   - Divisão por opções inventada: voo 140 € + bagagem 34 €, quarto privado 24 €/noite x 4 noites = 96 € (UE05 dá
//     24 €/noite; as 4 noites são as da viagem da entrevista), visita guiada 24 €; o voo de 4b custa 173 € para dar 303 €. Do BDD
//     e da entrevista vêm 294 €, 300 €, 303 €, 313 €, 322 €, 19 €, 34 € e 28 €.
//   - «Passar o limite» é ser estritamente maior: 300 € num limite de 300 € cabe.
//   - Repor uma opção põe-na de volta a contar (cortada := false). O UC-02 só pede que o total volte ao anterior.
//   - O limite é lido (vem do UC-01, F3); aqui é fixo para a proposta (const).
//
//   - O motivo do corte é texto livre e opcional; repor a opção apaga-o.
//   - Uma nova leitura do preço (MudarPreco) retira o sinal de desatualizada.
//
// (b) O que a funcionalidade deixa ambíguo
//   - Se mudar só os extras (MudarExtras) conta como nova leitura do site. Aqui não retira o sinal de
//     desatualizada, porque o preço base não foi relido.
//   - Se uma opção cortada com extras por confirmar deve continuar assinalada. Aqui não: não conta no total.
//   - Se o preço de uma opção cortada deve ser atualizado quando sobe. Aqui é: fica guardado e entra no total ao
//     repô-la.
//   - *a diz que, depois de atualizar o total, o sistema «volta a compará-lo com o limite». Aqui isso é chamar
//     VerificarLimite() depois de MudarPreco() (CenarioPrecoSobe); não há um método que faça as duas coisas.
//
// (c) O que o modelo deixa de fora, de propósito
//   - Ler as ofertas nos sites e detetar que um deixou de poder ser lido: sistema externo.
//   - 2b, transporte até ao aeroporto (US-29, Release 2). O glossário inclui-o no «Total por pessoa»; o total
//     deste modelo é o da Release 1.
//   - O que é só ecrã: «vê o preço de cada opção» e «a proposta mostra o total» são leituras dos campos.
//   - O grupo (Amigo A, Amigo B) e a resposta «depende do preço»: são contexto do UC-01 e do UC-04 (F2, F3).
//   - Trocar uma opção por outra da área 2 (4b, «troca uma opção»): pode fazer-se com CortarOpcao + AdicionarOpcao.
// =====================================================================================================
