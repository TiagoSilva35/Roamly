// F2. Decisão do grupo (UC-04: «Levar o grupo a decidir sobre a proposta»)
// Responsável: Tiago (T2) · Revisor: José
//
// Requisitos a especificar (ver relatório §3.2 e UC-04 em ../../2nd_submission/casos_de_uso/corrigidos/):
//   - Invariante: só membros do grupo têm respostas; cada resposta refere-se a uma versão da proposta.
//   - Garantia mínima: todos os membros veem a mesma versão, atual, da proposta.
//   - 5, 5a: «quem falta» é exatamente o conjunto de membros sem resposta à versão atual. [US-31]
//   - *a, *b: alterar um item ou subir um preço cria uma nova versão; respostas a versões
//     anteriores deixam de contar como aceitação. [US-14, US-08]
//   - 4a: itens com divergência são exatamente os que algum membro não aceita. [US-16]
//   - 6, 6b: só o organizador regista a decisão, ligada à versão atual, mesmo com membros em falta. [US-18]

// ============================================================================
// UC-04 - Levar o grupo a decidir sobre a proposta
//
// Feature (verbatim summary)
//
// Como organizador(a) do grupo
// Quero que cada membro diga em que datas pode ir e se aceita cada item
// da proposta
// Para registar o que o grupo combinou antes de o preço mudar
//
// ---------------------------------------------------------------------------
// STEP → DAFNY TRACEABILITY TABLE
// ---------------------------------------------------------------------------
//
// Contexto:
// "a proposta da viagem tem um total de 294 € por pessoa"
//   -> field TotalPerPerson
//
// "o grupo tem o organizador, o Amigo A e o Amigo B"
//   -> datatype MemberId
//
// ---------------------------------------------------------------------------
// Scenario: Todos podem ir nas datas propostas e aceitam todos os itens
//
// "organizador partilhou a proposta"
//   -> ShareProposal()
//
// "Amigo A e Amigo B podem ir"
//   -> ReplyCanAttend()
//
// "aceitam todos os itens"
//   -> AcceptItem()
//
// "organizador regista o que o grupo combinou"
//   -> RegisterDecision()
//
// "todos veem a decisão"
//   -> DecisionVisibleToAll()
//
// "não há divergência"
//   -> HasDivergence()
// ---------------------------------------------------------------------------
//
// Scenario: A proposta partilhada mostra o que foi cortado
//
// "visita à mina de sal foi cortada"
//   -> CutItem()
//
// "membro vê item cortado e motivo"
//   -> IsCut()
//      CutReasonKnown()
// ---------------------------------------------------------------------------
//
// Scenario: Um membro não abre a proposta
//
// "enviar resumo"
//   -> SendSummary()
//
// "continua em falta"
//   -> HasResponded()
// ---------------------------------------------------------------------------
//
// Scenario: Um membro não pode nas datas propostas
//
// "datas alternativas"
//   -> ReplyAlternativeDates()
//
// "datas da proposta não mudam"
//   -> ProposalDatesRemainUnchanged()
// ---------------------------------------------------------------------------
//
// Scenario: Um membro não aceita um item
//
// "dormitório não"
//   -> RejectItem()
//
// "há divergência"
//   -> HasDivergence()
// ---------------------------------------------------------------------------
//
// Scenario: Os membros demoram a responder
//
// "quem falta responder"
//   -> MissingResponse()
// ---------------------------------------------------------------------------
//
// Scenario: O grupo decide ao vivo
//
// "regista o combinado"
//   -> RegisterDecision()
// ---------------------------------------------------------------------------
//
// Scenario: O preço sobe 19€
//
// "alerta sem urgência"
//   -> PriceAlertIsNeutral()
//
// "novo total 313€"
//   -> IncreaseFlightPrice()
// ---------------------------------------------------------------------------
//
// Shared-state discussion
// ---------------------------------------------------------------------------
//
// All scenarios operate on the SAME ProposalState object.
//
// Potential conflict:
//
// - "Cut item" removes an item from the effective proposal.
// - "Accept item" can still exist historically.
//
// Resolution:
//
// The invariant never removes items from storage.
// An item may be marked Cut.
// Divergence and decisions are evaluated over the current proposal state.
// Thus scenarios preserve the same state space safely.
//
// Order-independence:
//
// AcceptItem and ReplyCanAttend are independent user actions.
// The model verifies either order because:
//
//   accepted[item][member]
//   availability[member]
//
// are stored independently.
//
// ============================================================================

module DecisaoGrupo {
  // TODO (T2): tipos, invariante de classe (Valid()), métodos com requires/ensures e implementação verificada.
  // -------------------------------------------------------------------------
  // Members explicitly appearing in the BDD specification.
  // -------------------------------------------------------------------------
  datatype MemberId =
      Organizer
    | FriendA
    | FriendB

  // -------------------------------------------------------------------------
  // Business items appearing in the proposal.
  // -------------------------------------------------------------------------
  datatype ItemId =
      Flight
    | Lodging
    | SaltMineVisit
    | Activity

  // -------------------------------------------------------------------------
  // Availability response.
  // -------------------------------------------------------------------------
  datatype Availability =
      ProposedDates
    | AlternativeDates

  // -------------------------------------------------------------------------
  // Stateful aggregate root.
  //
  // The document's DDD section describes:
  // Proposal, Group, Member, Availability, Opinion, Decision and Price Alert.
  // We model them inside one aggregate because the assignment requests
  // a single stateful class.
  // -------------------------------------------------------------------------
  class ProposalState {

    // ---------------------------------------------------------------------
    // Core proposal state.
    // ---------------------------------------------------------------------

    var Shared: bool
    var TotalPerPerson: int

    // Current proposal dates.
    var ProposalStart: int
    var ProposalEnd: int

    // Item state.
    var CutItems: set<ItemId>
    var CutReasons: map<ItemId,string>

    // Availability answers.
    var AvailabilityReplies: map<MemberId,Availability>

    // Alternative dates supplied by members.
    var AlternativeStart: map<MemberId,int>
    var AlternativeEnd: map<MemberId,int>

    // Item opinions.
    //
    // true  = accepted
    // false = rejected
    //
    var Opinions: map<(MemberId,ItemId),bool>

    // Human-readable comment such as:
    // "dormitório não"
    var OpinionReason: map<(MemberId,ItemId),string>

    // Proposal decision recorded by organizer.
    var DecisionRecorded: bool

    // Members who can see decision.
    var DecisionVisible: set<MemberId>

    // Summary-message status.
    var SummarySentTo: set<MemberId>

    // Price-alert state.
    var LastPriceIncrease: int
    var AlertText: string

    // ---------------------------------------------------------------------
    // Domain predicates.
    //
    // Business rules are named so specification and implementation use
    // exactly the same definitions.
    // ---------------------------------------------------------------------

    predicate IsMember(m: MemberId)
    {
      m == Organizer || m == FriendA || m == FriendB
    }

    predicate HasResponded(m: MemberId)
      reads this
    {
      m in AvailabilityReplies
    }

    predicate HasOpinion(m: MemberId, i: ItemId)
      reads this
    {
      (m,i) in Opinions
    }

    // ---------------------------------------------------------------------
    // Divergence:
    //
    // A divergence exists when at least one member rejects an item.
    //
    // This implements:
    // "o organizador vê em que itens há divergência"
    // ---------------------------------------------------------------------
    predicate HasDivergence()
      reads this
    {
      exists m,i ::
        (m,i) in Opinions &&
        Opinions[(m,i)] == false
    }

    predicate DecisionVisibleToAll()
      reads this
    {
      Organizer in DecisionVisible &&
      FriendA in DecisionVisible &&
      FriendB in DecisionVisible
    }

    predicate CutReasonKnown(i: ItemId)
      reads this
    {
      i in CutItems && i in CutReasons
    }

    predicate PriceAlertIsNeutral()
      reads this
    {
      AlertText == "subiu"
    }

    predicate ProposalDatesRemainUnchanged(oldS:int, oldE:int)
      reads this
    {
      ProposalStart == oldS &&
      ProposalEnd == oldE
    }

    // ---------------------------------------------------------------------
    // Aggregate invariant.
    //
    // Every conjunct is commented.
    // ---------------------------------------------------------------------
    ghost predicate Valid()
      reads this
    {
      // Total can never be negative.
      TotalPerPerson >= 0 &&

      // Interval is well formed.
      ProposalStart <= ProposalEnd &&

      // Every cut item has a reason.
      (forall i :: i in CutItems ==> i in CutReasons) &&

      // Increase amount cannot be negative.
      LastPriceIncrease >= 0 &&

      // Decision visibility implies decision exists.
      ((DecisionVisible != {}) ==> DecisionRecorded)
    }

    // ---------------------------------------------------------------------
    // Constructor.
    // ---------------------------------------------------------------------
    constructor ()
      ensures Valid()
      ensures !Shared
      ensures TotalPerPerson == 294
      ensures ProposalStart == 6
      ensures ProposalEnd == 10
      ensures CutItems == {}
      ensures CutReasons == map[]
      ensures AvailabilityReplies == map[]
      ensures Opinions == map[]
      ensures !HasDivergence()
      ensures DecisionRecorded == false
      ensures DecisionVisible == {}
      ensures SummarySentTo == {}
    {
      Shared := false;
      TotalPerPerson := 294;

      ProposalStart := 6;
      ProposalEnd := 10;

      CutItems := {};
      CutReasons := map[];

      AvailabilityReplies := map[];
      AlternativeStart := map[];
      AlternativeEnd := map[];

      Opinions := map[];
      OpinionReason := map[];

      DecisionRecorded := false;
      DecisionVisible := {};

      SummarySentTo := {};

      LastPriceIncrease := 0;
      AlertText := "";

      new;
      assert !HasDivergence();
      assert Valid();
    }

    // ---------------------------------------------------------------------
    // Share proposal.
    // ---------------------------------------------------------------------
    method ShareProposal()
      requires Valid()
      requires !HasDivergence()
      modifies this
      ensures Valid()
      ensures Shared
      ensures !HasDivergence()
      ensures TotalPerPerson == old(TotalPerPerson)
      ensures AvailabilityReplies == old(AvailabilityReplies)
      ensures Opinions == old(Opinions)
      ensures CutItems == old(CutItems)
    {
      Shared := true;
    }

    // ---------------------------------------------------------------------
    // Member accepts proposed dates.
    // ---------------------------------------------------------------------
    method ReplyCanAttend(m: MemberId)
      requires Valid()
      requires !HasDivergence()
      requires m != Organizer
      modifies this
      ensures Valid()
      ensures !HasDivergence()
      ensures m in AvailabilityReplies
      ensures AvailabilityReplies == old(AvailabilityReplies)[m := ProposedDates]
      ensures AvailabilityReplies[m] == ProposedDates
    {
      AvailabilityReplies := AvailabilityReplies[m := ProposedDates];
    }

    // ---------------------------------------------------------------------
    // Member gives alternative dates.
    // ---------------------------------------------------------------------
    method ReplyAlternativeDates(
      m: MemberId,
      startDate: int,
      endDate: int)
      requires Valid()
      requires m != Organizer
      requires startDate <= endDate
      modifies this
      ensures Valid()
      ensures m in AvailabilityReplies
      ensures AvailabilityReplies[m] == AlternativeDates
      ensures m in AlternativeStart
      ensures AlternativeStart[m] == startDate
      ensures m in AlternativeEnd
      ensures AlternativeEnd[m] == endDate
      ensures ProposalStart == old(ProposalStart)
      ensures ProposalEnd == old(ProposalEnd)
    {
      AvailabilityReplies :=
        AvailabilityReplies[m := AlternativeDates];

      AlternativeStart :=
        AlternativeStart[m := startDate];

      AlternativeEnd :=
        AlternativeEnd[m := endDate];
    }

    // ---------------------------------------------------------------------
    // Accept item.
    // ---------------------------------------------------------------------
    method AcceptItem(m: MemberId, i: ItemId)
      requires Valid()
      requires !HasDivergence()
      requires m != Organizer
      modifies this
      ensures Valid()
      ensures (m,i) in Opinions
      ensures Opinions == old(Opinions)[(m,i) := true]
      ensures Opinions[(m,i)]
      ensures !HasDivergence()
      ensures AvailabilityReplies == old(AvailabilityReplies)
      ensures CutItems == old(CutItems)
    {
      Opinions := Opinions[(m,i) := true];
    }

    // ---------------------------------------------------------------------
    // Reject item.
    // ---------------------------------------------------------------------
    method RejectItem(m: MemberId, i: ItemId, reason: string)
      requires Valid()
      requires m != Organizer
      modifies this
      ensures Valid()
      ensures (m,i) in Opinions
      ensures Opinions == old(Opinions)[(m,i) := false]
      ensures Opinions[(m,i)] == false
      ensures HasDivergence()
    {
      Opinions := Opinions[(m,i) := false];
      OpinionReason := OpinionReason[(m,i) := reason];
    }

    // ---------------------------------------------------------------------
    // Cut item.
    // ---------------------------------------------------------------------
    method CutItem(i: ItemId, reason: string)
      requires Valid()
      modifies this
      ensures Valid()
      ensures i in CutItems
      ensures CutItems == old(CutItems) + {i}
      ensures i in CutReasons
      ensures CutReasons == old(CutReasons)[i := reason]
      ensures CutReasonKnown(i)
      ensures TotalPerPerson == old(TotalPerPerson)
      ensures AvailabilityReplies == old(AvailabilityReplies)
      ensures Opinions == old(Opinions)
    {
      CutItems := CutItems + {i};
      CutReasons := CutReasons[i := reason];
    }

    // ---------------------------------------------------------------------
    // Send proposal summary.
    // ---------------------------------------------------------------------
    method SendSummary(m: MemberId)
      requires Valid()
      modifies this
      ensures Valid()
      ensures m in SummarySentTo
      ensures AvailabilityReplies == old(AvailabilityReplies)
      ensures Opinions == old(Opinions)
    {
      SummarySentTo := SummarySentTo + {m};
    }

    // ---------------------------------------------------------------------
    // Register final group decision.
    // ---------------------------------------------------------------------
    method RegisterDecision()
      requires Valid()
      requires !HasDivergence()
      modifies this
      ensures Valid()
      ensures !HasDivergence()
      ensures DecisionRecorded
      ensures DecisionVisibleToAll()
    {
      DecisionRecorded := true;
      DecisionVisible :=
        {Organizer, FriendA, FriendB};
    }

    // ---------------------------------------------------------------------
    // Price increase.
    //
    // Implements FM.2 / US-08:
    // alert says ONLY how much it increased.
    // ---------------------------------------------------------------------
    method IncreaseFlightPrice(amount: int)
      requires Valid()
      requires amount >= 0
      modifies this
      ensures Valid()
      ensures TotalPerPerson == old(TotalPerPerson) + amount
      ensures LastPriceIncrease == amount
      ensures PriceAlertIsNeutral()
    {
      TotalPerPerson := TotalPerPerson + amount;
      LastPriceIncrease := amount;
      AlertText := "subiu";
    }
  }

  // =========================================================================
  // EXECUTABLE BDD SCENARIOS
  // =========================================================================

  method Scenario_AllMembersAccept()
  {
    var s := new ProposalState();

    // Given
    s.ShareProposal();

    // Two plausible orders:
    // availability before opinions

    s.ReplyCanAttend(FriendA);
    s.ReplyCanAttend(FriendB);

    s.AcceptItem(FriendA,Lodging);
    s.AcceptItem(FriendB,Lodging);

    // When
    s.RegisterDecision();

    // Then
    assert s.DecisionVisibleToAll();
    assert !s.HasDivergence();
  }

  method Scenario_AllMembersAccept_ReversedOrder()
  {
    var s := new ProposalState();

    s.ShareProposal();

    // opinions first

    s.AcceptItem(FriendA,Lodging);
    s.AcceptItem(FriendB,Lodging);

    s.ReplyCanAttend(FriendA);
    s.ReplyCanAttend(FriendB);

    s.RegisterDecision();

    assert s.DecisionVisibleToAll();
    assert !s.HasDivergence();
  }

  method Scenario_ShowsCutItem()
  {
    var s := new ProposalState();

    // Given
    s.CutItem(SaltMineVisit,
      "fora do orçamento");

    // When
    s.ShareProposal();

    // Then
    assert SaltMineVisit in s.CutItems;
    assert s.CutReasonKnown(SaltMineVisit);
    assert s.TotalPerPerson == 294;
  }

  method Scenario_MemberDoesNotOpenProposal()
  {
    var s := new ProposalState();

    s.ShareProposal();

    // When
    s.SendSummary(FriendA);

    // Then
    assert FriendA in s.SummarySentTo;
    assert !s.HasResponded(FriendA);
  }

  method Scenario_AlternativeDates()
  {
    var s := new ProposalState();

    s.ShareProposal();

    var oldStart := s.ProposalStart;
    var oldEnd := s.ProposalEnd;

    // When
    s.ReplyAlternativeDates(FriendB,13,17);

    // Then
    assert s.AlternativeStart[FriendB] == 13;
    assert s.AlternativeEnd[FriendB] == 17;

    assert s.ProposalDatesRemainUnchanged(
      oldStart,
      oldEnd);
  }

  method Scenario_ItemRejected()
  {
    var s := new ProposalState();

    s.ShareProposal();

    // When
    s.RejectItem(
      FriendA,
      Lodging,
      "dormitório não");

    // Then
    assert s.Opinions[(FriendA,Lodging)] == false;
    assert s.HasDivergence();
  }

  method Scenario_SlowResponses()
  {
    var s := new ProposalState();

    s.ShareProposal();

    // FriendA answered.
    s.ReplyCanAttend(FriendA);
    s.AcceptItem(FriendA,Lodging);

    // FriendB still missing.

    // Then
    assert s.HasResponded(FriendA);
    assert !s.HasResponded(FriendB);

    assert s.Opinions[(FriendA,Lodging)];
  }

  method Scenario_LiveDecisionAroundOnePhone()
  {
    var s := new ProposalState();

    s.ShareProposal();

    s.RegisterDecision();

    assert s.DecisionVisibleToAll();
  }

  method Scenario_FlightPriceIncrease()
  {
    var s := new ProposalState();

    s.ShareProposal();

    // When
    s.IncreaseFlightPrice(19);

    // Then
    assert s.LastPriceIncrease == 19;

    assert s.PriceAlertIsNeutral();

    assert s.TotalPerPerson == 313;
  }

  // =========================================================================
  // EXTRA NEGATIVE / EDGE SCENARIOS
  // =========================================================================

  method Edge_NoDivergenceWithoutRejection()
  {
    var s := new ProposalState();

    s.AcceptItem(FriendA,Lodging);

    assert !s.HasDivergence();
  }

  method Edge_DecisionBeforeAllResponses()
  {
    var s := new ProposalState();

    // US-18 explicitly allows this.

    s.RegisterDecision();

    assert s.DecisionRecorded;
    assert s.DecisionVisibleToAll();
  }

  method Edge_ZeroPriceIncrease()
  {
    var s := new ProposalState();

    s.IncreaseFlightPrice(0);

    assert s.TotalPerPerson == 294;
    assert s.PriceAlertIsNeutral();
  }

  // =========================================================================
  // Main
  // =========================================================================

  method Main()
  {
    Scenario_AllMembersAccept();
    Scenario_AllMembersAccept_ReversedOrder();

    Scenario_ShowsCutItem();
    Scenario_MemberDoesNotOpenProposal();
    Scenario_AlternativeDates();
    Scenario_ItemRejected();
    Scenario_SlowResponses();
    Scenario_LiveDecisionAroundOnePhone();
    Scenario_FlightPriceIncrease();

    Edge_NoDivergenceWithoutRejection();
    Edge_DecisionBeforeAllResponses();
    Edge_ZeroPriceIncrease();
  }
}
