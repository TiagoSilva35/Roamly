// F2. Decisão do grupo (UC-04: «Levar o grupo a decidir sobre a proposta»)
// Responsável: Tiago (T2) · Revisor: José
// Primeiro rascunho: João (commit a2f028a); reescrito por Tiago a partir da lista de requisitos abaixo.
//
// Requisitos especificados (relatório §3.2; UC-04 em ../../2nd_submission/casos_de_uso/corrigidos/):
//   - Invariante: só membros do grupo (e não o organizador) têm respostas; cada resposta refere-se
//     a uma versão da proposta, a atual ou uma anterior.                          [Valid()]
//   - Garantia mínima: todos os membros veem a mesma versão, atual, da proposta;
//     as datas e opiniões já dadas ficam guardadas.          [PropostaVista, TodosVeemOMesmo, *a/*b]
//   - 5, 5a: «quem falta» é exatamente o conjunto de membros sem resposta à versão atual. [US-31]
//   - 2a: enviar um resumo a um membro não conta como resposta; continua em falta.   [US-14]
//   - 3a: responder com outras datas não muda as datas da proposta.                 [US-15]
//   - 4a: os itens com divergência são exatamente os que algum membro não aceita.   [US-16]
//   - *a, *b: alterar ou cortar um item, ou subir um preço, cria uma nova versão; as respostas
//     anteriores ficam guardadas mas deixam de contar como aceitação.           [US-14, US-08]
//   - *b: o alerta diz só de quanto subiu; o total sobe exatamente esse valor.       [US-08]
//   - 6, 6a, 6b, 7: só o organizador regista a decisão, ligada à versão atual, mesmo com membros
//     em falta ou com divergência; todos os membros a veem.                         [US-18]
//
// Convenções: valores em cêntimos (nat); datas em dias (nat) desde uma data de referência.
// O total por pessoa é calculado pela F1 (UC-02, incluído pelo UC-04): quando um item muda,
// o novo total chega como argumento. Só a subida de preço (*b) é aritmética desta funcionalidade.

module DecisaoGrupo {

  type Membro = string
  type Item = string

  datatype Option<T> = None | Some(value: T)

  // Disponibilidade: se o membro pode nas datas propostas, ou em que outras datas pode (passo 3, 3a).
  datatype Disponibilidade = DatasPropostas | OutrasDatas(inicio: nat, fim: nat)

  // Opinião de um membro sobre um item (passo 4): «Concordo» / «Prefiro outra».
  datatype Opiniao = Concordo | PrefiroOutra

  // A resposta de um membro fica ligada à versão da proposta a que respondeu.
  datatype Resposta = Resposta(versao: nat, disponibilidade: Disponibilidade, opinioes: map<Item, Opiniao>)

  // O que o grupo combinou, ligado à versão da proposta em que foi registado (passos 6 e 7).
  datatype Decisao = Decisao(versao: nat, texto: string)

  // O que cada membro vê quando abre a proposta partilhada (passo 2 e passo 7).
  datatype Vista = Vista(versao: nat, inicio: nat, fim: nat, itensAtivos: set<Item>,
                         cortados: map<Item, string>, totalPorPessoa: nat, decisao: Option<Decisao>)

  predicate DisponibilidadeValida(d: Disponibilidade)
  {
    d.OutrasDatas? ==> d.inicio <= d.fim
  }

  class Proposta {

    // ---------------------------------------------------------------- grupo (fixo)
    const organizador: Membro
    const membros: set<Membro>

    // ---------------------------------------------------------------- proposta
    var versao: nat                      // sobe a cada alteração depois de partilhar (*a, *b)
    var partilhada: bool
    var inicio: nat                      // datas propostas
    var fim: nat
    var itens: set<Item>                 // todos os itens, incluindo os cortados (nunca se apagam)
    var cortados: map<Item, string>      // item cortado -> motivo (passo 2)
    var precos: map<Item, nat>           // preço por pessoa, em cêntimos
    var totalPorPessoa: nat              // calculado pela F1

    // ---------------------------------------------------------------- decisão
    var respostas: map<Membro, Resposta>
    var decisao: Option<Decisao>
    var resumoEnviado: set<Membro>       // 2a
    var ultimoAlerta: Option<nat>        // *b: de quanto subiu, e nada mais

    // ================================================================ predicados do domínio

    // Quem tem de responder: os membros do grupo, menos o organizador.
    function Convidados(): set<Membro>
    {
      membros - {organizador}
    }

    function ItensAtivos(): set<Item>
      reads this
    {
      itens - cortados.Keys
    }

    // Um membro respondeu se tem uma resposta à versão atual.
    predicate Respondeu(m: Membro)
      reads this
    {
      m in respostas && respostas[m].versao == versao
    }

    function QuemRespondeu(): set<Membro>
      reads this
    {
      set m | m in Convidados() && Respondeu(m)
    }

    // 5, 5a: quem ainda falta responder à versão atual.
    function QuemFalta(): set<Membro>
      reads this
    {
      set m | m in Convidados() && !Respondeu(m)
    }

    // O membro aceita o item na versão atual.
    predicate Aceita(m: Membro, i: Item)
      reads this
    {
      Respondeu(m) && i in respostas[m].opinioes && respostas[m].opinioes[i] == Concordo
    }

    predicate NaoAceita(m: Membro, i: Item)
      reads this
    {
      Respondeu(m) && i in respostas[m].opinioes && respostas[m].opinioes[i] == PrefiroOutra
    }

    // 4a: itens ativos em que algum membro não aceita, na versão atual.
    function ItensEmDivergencia(): set<Item>
      reads this
    {
      set i | i in ItensAtivos() && exists m :: m in Convidados() && NaoAceita(m, i)
    }

    // A decisão registada refere-se à versão que o grupo está a ver.
    predicate DecisaoAtual()
      reads this
    {
      decisao.Some? && decisao.value.versao == versao
    }

    // Garantia mínima: o que um membro vê não depende de quem é; é sempre a versão atual.
    function PropostaVista(m: Membro): Vista
      requires m in membros
      reads this
    {
      Vista(versao, inicio, fim, ItensAtivos(), cortados, totalPorPessoa, decisao)
    }

    // ================================================================ invariante de classe

    ghost predicate Valid()
      reads this
    {
      // O grupo tem exatamente um organizador, que é membro.
      organizador in membros &&
      // As datas propostas formam uma janela válida.
      inicio <= fim &&
      // Só se cortam itens da proposta; cada item tem preço.
      cortados.Keys <= itens &&
      precos.Keys == itens &&
      // Só membros (não o organizador) têm respostas, e cada resposta é a uma versão já existente.
      respostas.Keys <= Convidados() &&
      (forall m :: m in respostas ==> respostas[m].versao <= versao) &&
      // As opiniões referem-se a itens da proposta e as datas alternativas são válidas.
      (forall m :: m in respostas ==> respostas[m].opinioes.Keys <= itens) &&
      (forall m :: m in respostas ==> DisponibilidadeValida(respostas[m].disponibilidade)) &&
      // Antes de partilhar não há respostas nem decisão.
      (!partilhada ==> respostas == map[] && decisao.None?) &&
      // A decisão refere-se a uma versão já existente.
      (decisao.Some? ==> decisao.value.versao <= versao) &&
      // Só se envia resumo a quem tem de responder.
      resumoEnviado <= Convidados()
    }

    // ================================================================ construtor

    constructor (organizador: Membro, membros: set<Membro>, inicio: nat, fim: nat,
                 precos: map<Item, nat>, totalPorPessoa: nat)
      requires organizador in membros
      requires inicio <= fim
      ensures Valid()
      ensures this.organizador == organizador && this.membros == membros
      ensures this.inicio == inicio && this.fim == fim
      ensures itens == precos.Keys && this.precos == precos && cortados == map[]
      ensures this.totalPorPessoa == totalPorPessoa
      ensures versao == 0 && !partilhada
      ensures respostas == map[] && decisao == None && resumoEnviado == {} && ultimoAlerta == None
    {
      this.organizador := organizador;
      this.membros := membros;
      this.inicio := inicio;
      this.fim := fim;
      itens := precos.Keys;
      cortados := map[];
      this.precos := precos;
      this.totalPorPessoa := totalPorPessoa;
      versao := 0;
      partilhada := false;
      respostas := map[];
      decisao := None;
      resumoEnviado := {};
      ultimoAlerta := None;
    }

    // ================================================================ lemas

    // Garantia mínima: dois membros quaisquer veem exatamente a mesma proposta.
    lemma TodosVeemOMesmo(m1: Membro, m2: Membro)
      requires Valid()
      requires m1 in membros && m2 in membros
      ensures PropostaVista(m1) == PropostaVista(m2)
      ensures PropostaVista(m1).versao == versao
    {
    }

    // Passo 5: cada convidado ou já respondeu ou está em falta, nunca as duas coisas.
    lemma PainelParticao()
      requires Valid()
      ensures QuemRespondeu() + QuemFalta() == Convidados()
      ensures QuemRespondeu() * QuemFalta() == {}
    {
    }

    // ================================================================ métodos

    // Passo 1 (e 3a, que volta ao passo 1): o organizador partilha a proposta.
    method Partilhar(quem: Membro)
      requires Valid()
      requires quem == organizador
      modifies this
      ensures Valid()
      ensures partilhada
      ensures versao == old(versao) && respostas == old(respostas) && decisao == old(decisao)
      ensures ItensAtivos() == old(ItensAtivos()) && totalPorPessoa == old(totalPorPessoa)
      ensures inicio == old(inicio) && fim == old(fim) && cortados == old(cortados)
      ensures QuemFalta() == old(QuemFalta())
    {
      partilhada := true;
    }

    // Passos 3 e 4: um membro indica as suas datas e a sua opinião sobre cada item ativo.
    method Responder(m: Membro, d: Disponibilidade, opinioes: map<Item, Opiniao>)
      requires Valid()
      requires partilhada
      requires m in Convidados()
      requires DisponibilidadeValida(d)
      requires opinioes.Keys == ItensAtivos()
      modifies this
      ensures Valid()
      ensures respostas == old(respostas)[m := Resposta(versao, d, opinioes)]
      ensures Respondeu(m)
      // 5, 5a: sai de «quem falta» exatamente este membro.
      ensures QuemFalta() == old(QuemFalta()) - {m}
      ensures QuemRespondeu() == old(QuemRespondeu()) + {m}
      // 3a: as outras datas ficam como alternativa; as datas da proposta não mudam.
      ensures inicio == old(inicio) && fim == old(fim)
      ensures versao == old(versao) && ItensAtivos() == old(ItensAtivos())
      ensures totalPorPessoa == old(totalPorPessoa) && decisao == old(decisao)
    {
      respostas := respostas[m := Resposta(versao, d, opinioes)];
    }

    // 2a: o organizador envia um resumo a quem não abre a proposta; esse membro continua em falta.
    method EnviarResumo(quem: Membro, m: Membro)
      requires Valid()
      requires partilhada
      requires quem == organizador
      requires m in Convidados()
      modifies this
      ensures Valid()
      ensures resumoEnviado == old(resumoEnviado) + {m}
      ensures respostas == old(respostas) && versao == old(versao)
      ensures QuemFalta() == old(QuemFalta())
    {
      resumoEnviado := resumoEnviado + {m};
    }

    // *a: o organizador troca uma opção (ou junta uma nova) depois de partilhar.
    // O novo total vem da F1 (UC-02).
    method AlterarItem(quem: Membro, i: Item, preco: nat, novoTotal: nat)
      requires Valid()
      requires partilhada
      requires quem == organizador
      modifies this
      ensures Valid()
      ensures versao == old(versao) + 1
      ensures i in ItensAtivos() && precos == old(precos)[i := preco]
      ensures totalPorPessoa == novoTotal
      // Garantia mínima: as respostas ficam guardadas...
      ensures respostas == old(respostas)
      // ...mas nenhuma conta como resposta (nem aceitação) à nova versão.
      ensures QuemFalta() == Convidados()
      ensures forall m, j :: !Aceita(m, j)
      ensures ItensEmDivergencia() == {}
      ensures !DecisaoAtual() && decisao == old(decisao)
    {
      itens := itens + {i};
      cortados := cortados - {i};
      precos := precos[i := preco];
      totalPorPessoa := novoTotal;
      versao := versao + 1;
    }

    // *a (passo 2): o organizador corta um item; continua na proposta, riscado, com o motivo.
    method CortarItem(quem: Membro, i: Item, motivo: string, novoTotal: nat)
      requires Valid()
      requires partilhada
      requires quem == organizador
      requires i in ItensAtivos()
      modifies this
      ensures Valid()
      ensures versao == old(versao) + 1
      ensures i in itens && i !in ItensAtivos()
      ensures cortados == old(cortados)[i := motivo]
      ensures itens == old(itens) && precos == old(precos)
      ensures totalPorPessoa == novoTotal
      ensures respostas == old(respostas)
      ensures QuemFalta() == Convidados()
      ensures forall m, j :: !Aceita(m, j)
      ensures !DecisaoAtual() && decisao == old(decisao)
    {
      cortados := cortados[i := motivo];
      totalPorPessoa := novoTotal;
      versao := versao + 1;
    }

    // *b: o preço de uma opção sobe enquanto o grupo decide.
    // O sistema avisa de quanto subiu (sem urgência) e o total sobe exatamente esse valor.
    method SubirPreco(i: Item, aumento: nat)
      requires Valid()
      requires partilhada
      requires i in ItensAtivos()
      requires aumento > 0
      modifies this
      ensures Valid()
      ensures versao == old(versao) + 1
      ensures precos == old(precos)[i := old(precos)[i] + aumento]
      ensures totalPorPessoa == old(totalPorPessoa) + aumento
      ensures ultimoAlerta == Some(aumento)
      ensures ItensAtivos() == old(ItensAtivos()) && cortados == old(cortados)
      ensures respostas == old(respostas)
      ensures QuemFalta() == Convidados()
      ensures forall m, j :: !Aceita(m, j)
      ensures !DecisaoAtual() && decisao == old(decisao)
    {
      precos := precos[i := precos[i] + aumento];
      totalPorPessoa := totalPorPessoa + aumento;
      ultimoAlerta := Some(aumento);
      versao := versao + 1;
    }

    // 6, 6a, 6b, 7: só o organizador regista o que o grupo combinou, ligado à versão atual.
    // Não exige que todos tenham respondido (6b) nem que não haja divergência (4a: «mantém-no»).
    method RegistarDecisao(quem: Membro, texto: string)
      requires Valid()
      requires partilhada
      requires quem == organizador
      modifies this
      ensures Valid()
      ensures decisao == Some(Decisao(versao, texto))
      ensures DecisaoAtual()
      ensures versao == old(versao) && respostas == old(respostas)
      ensures ItensAtivos() == old(ItensAtivos()) && cortados == old(cortados)
      ensures totalPorPessoa == old(totalPorPessoa) && inicio == old(inicio) && fim == old(fim)
      ensures QuemFalta() == old(QuemFalta())
      // 7: todos os membros, incluindo os que estão em falta, veem a decisão.
      ensures forall m :: m in membros ==> PropostaVista(m).decisao == Some(Decisao(versao, texto))
    {
      decisao := Some(Decisao(versao, texto));
    }
  }

  // ==================================================================== cenários BDD verificados
  // Cada método segue um cenário de ../../2nd_submission/bdd/UC-04-decide-with-the-group.feature,
  // com os valores do Contexto: total de 294 € por pessoa (29400 cêntimos) e três membros.

  method NovaProposta() returns (p: Proposta)
    ensures fresh(p) && p.Valid() && p.partilhada
    ensures p.organizador == "Organizador" && p.membros == {"Organizador", "Amigo A", "Amigo B"}
    ensures p.Convidados() == {"Amigo A", "Amigo B"}
    ensures p.ItensAtivos() == {"voo", "alojamento", "mina de sal"}
    ensures p.totalPorPessoa == 29400 && p.versao == 0
    ensures p.inicio == 6 && p.fim == 10
    ensures p.respostas == map[] && p.decisao == None
  {
    var precos := map["voo" := 9800, "alojamento" := 12600, "mina de sal" := 7000];
    p := new Proposta("Organizador", {"Organizador", "Amigo A", "Amigo B"}, 6, 10, precos, 29400);
    p.Partilhar("Organizador");
  }

  // Cenário principal: todos podem ir e aceitam tudo; o organizador regista e todos veem.
  method Cenario_TodosAceitam()
  {
    var p := NovaProposta();
    var tudo := map["voo" := Concordo, "alojamento" := Concordo, "mina de sal" := Concordo];
    p.Responder("Amigo A", DatasPropostas, tudo);
    p.Responder("Amigo B", DatasPropostas, tudo);
    assert p.QuemFalta() == {};
    assert p.ItensEmDivergencia() == {};
    p.RegistarDecisao("Organizador", "vamos de 6 a 10");
    assert p.DecisaoAtual();
    assert p.PropostaVista("Amigo B").decisao == p.PropostaVista("Organizador").decisao;
  }

  // 2a e 5a: um membro não abre a proposta; recebe o resumo e continua em falta.
  method Cenario_MembroNaoAbre()
  {
    var p := NovaProposta();
    var tudo := map["voo" := Concordo, "alojamento" := Concordo, "mina de sal" := Concordo];
    p.Responder("Amigo A", DatasPropostas, tudo);
    p.EnviarResumo("Organizador", "Amigo B");
    assert "Amigo B" in p.QuemFalta();
    assert p.QuemFalta() == {"Amigo B"};
  }

  // 3a: um membro só pode noutras datas; as datas da proposta não mudam.
  method Cenario_OutrasDatas()
  {
    var p := NovaProposta();
    var tudo := map["voo" := Concordo, "alojamento" := Concordo, "mina de sal" := Concordo];
    p.Responder("Amigo B", OutrasDatas(13, 17), tudo);
    assert p.inicio == 6 && p.fim == 10;
    assert p.respostas["Amigo B"].disponibilidade == OutrasDatas(13, 17);
  }

  // 4a: um membro não aceita o alojamento; esse é o único item com divergência.
  method Cenario_Divergencia()
  {
    var p := NovaProposta();
    var semDormitorio := map["voo" := Concordo, "alojamento" := PrefiroOutra, "mina de sal" := Concordo];
    p.Responder("Amigo A", DatasPropostas, semDormitorio);
    assert p.NaoAceita("Amigo A", "alojamento");
    assert !p.NaoAceita("Amigo A", "voo");
    assert p.ItensEmDivergencia() == {"alojamento"};
  }

  // 6b: o organizador regista a decisão com um membro em falta; esse membro também a vê.
  method Cenario_DecisaoComMembroEmFalta()
  {
    var p := NovaProposta();
    var tudo := map["voo" := Concordo, "alojamento" := Concordo, "mina de sal" := Concordo];
    p.Responder("Amigo A", DatasPropostas, tudo);
    p.RegistarDecisao("Organizador", "combinado ao vivo");
    assert "Amigo B" in p.QuemFalta();
    assert p.PropostaVista("Amigo B").decisao.Some?;
  }

  // *b: o voo sobe 19 €; o total passa a 313 € e as respostas anteriores deixam de contar.
  method Cenario_SubidaDePreco()
  {
    var p := NovaProposta();
    var tudo := map["voo" := Concordo, "alojamento" := Concordo, "mina de sal" := Concordo];
    p.Responder("Amigo A", DatasPropostas, tudo);
    assert p.Aceita("Amigo A", "voo");
    p.SubirPreco("voo", 1900);
    assert p.totalPorPessoa == 31300;
    assert p.ultimoAlerta == Some(1900);
    assert !p.Aceita("Amigo A", "voo");
    assert "Amigo A" in p.respostas;          // a resposta antiga fica guardada
    assert p.QuemFalta() == {"Amigo A", "Amigo B"};
  }

  // *a: depois de registada, cortar um item cria uma nova versão; a decisão deixa de ser atual.
  method Cenario_CorteDepoisDaDecisao()
  {
    var p := NovaProposta();
    p.RegistarDecisao("Organizador", "versão 0");
    p.CortarItem("Organizador", "mina de sal", "fora do orçamento", 22400);
    assert !p.DecisaoAtual();
    assert "mina de sal" in p.PropostaVista("Amigo A").cortados;
    assert p.PropostaVista("Amigo A").versao == 1;
  }
}
