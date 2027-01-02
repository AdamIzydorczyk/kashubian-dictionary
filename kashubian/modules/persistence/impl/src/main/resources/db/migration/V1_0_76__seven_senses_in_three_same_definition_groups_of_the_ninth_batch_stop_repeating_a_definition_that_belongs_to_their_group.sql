-- Seven senses in three same-definition groups of the ninth batch stop repeating a definition that
-- belongs to their group. Sheet: dictionary/db/audit/rewording-batch-07i-same-definition.csv, applied under
-- the owner's standing instruction of 2027-01-02 (D53). This is the group-wise batch promised at 07g/07h: the
-- seven multi-member groups of the class snapshot (groups where three or four senses claim one text in one
-- article) were all examined; three are wordable and applied — the *mamczin quartet (one text claimed by four
-- possessive adjectives of four different base words: wet nurse's / nanny's / mum's / maternal; their
-- “substantive” flag came from the (possessive adj.) annotation in the en rows, not from content), the
-- barch/òbark trio (the shared text states the bzik/Fimmel reading; głupota/obłęd and the “brak piątej
-- klepki” person idiom get their own wordings) and the niezgara trio (the shared text states nieżyczliwość;
-- niechęć and uprzedzenie are worded from their own rows). Two groups are held: miesączkòwac 23570 (46739's
-- answers are a strict subset of 26690's and both duplicate 26689 — a merge question, the 08a shape) and
-- òpòsladë/zewsladë 34362+37014 (47014 w tyle and 47015 z tyłu overlap substantively — a merge/split decision
-- for the owner). The keeper of each applied group keeps the shared text — it is the text the group's
-- evidence actually supports.
--
-- Measured against this schema state (1.0.75) before writing and asserted by the guards below: the class is
-- 207 groups / 224 pairs; each applied group claims exactly its listed member set inside each named article
-- (the barch group under two articles, barch* and òbark*); no draft states any definition text that exists
-- anywhere in the corpus, and no two drafts are alike. After the repair the class is 203 groups / 209 pairs —
-- measured on a scratch copy before this file was written: seven senses re-worded, fifteen pairs and four
-- groups gone (six from the quartet, three per article of the barch trio, three from the niezgara trio).
-- No answer row, sentence, sense, meaning, entry or word form is touched, and no text row but these seven
-- definition rows changes.

-- ---------------------------------------------------------------------------
-- 0. the senses re-worded, and the groups (article, text, exact member set) they belong to
-- ---------------------------------------------------------------------------
create temp table v76_senses (sense_id bigint primary key, old_definition_pl text not null,
                              new_definition_pl text not null);
insert into v76_senses (sense_id, old_definition_pl, new_definition_pl) values
    (42516, $d76$Przymiotnik dzierżawczy od słowa mamka - należący do osoby tak nazwanej, właściwy dla niej.$d76$, $d76$Niańczyn: przymiotnik dzierżawczy od niańka — należący do niani lub przez nią posiadany.$d76$),
    (42517, $d76$Przymiotnik dzierżawczy od słowa mamka - należący do osoby tak nazwanej, właściwy dla niej.$d76$, $d76$Mamin: przymiotnik dzierżawczy od mama — należący do mamy, przez nią posiadany (mamin synek).$d76$),
    (46835, $d76$Przymiotnik dzierżawczy od słowa mamka - należący do osoby tak nazwanej, właściwy dla niej.$d76$, $d76$Mateczczyn: przymiotnik dzierżawczy od mateczka — należący do matki, macierzyński (rzadkie).$d76$),
    (10100, $d76$U ludzi: stan, w którym pojawia się zakłócenie toku myślenia lub uporczywe powtarzanie pewnego typu myśli, wywołane trudnym do rozwiązania problemem.$d76$, $d76$Głupota, szaleństwo, bezsens; absurdalne pomysły i brednie.$d76$),
    (42206, $d76$U ludzi: stan, w którym pojawia się zakłócenie toku myślenia lub uporczywe powtarzanie pewnego typu myśli, wywołane trudnym do rozwiązania problemem.$d76$, $d76$Ktoś, komu brakuje piątej klepki; człowiek niemądry, z pomrocznością (Człowiek z barchã).$d76$),
    (31338, $d76$Nieprzyjazne uczucie względem kogoś.$d76$, $d76$Niechęć, awersja, opór przed czymś; wstręt do czegoś lub kogoś.$d76$),
    (46698, $d76$Nieprzyjazne uczucie względem kogoś.$d76$, $d76$Uprzedzenie, stronniczość; nieprzychylny osąd z góry; też: uprzedzenie z wyprzedzeniem.$d76$);
;

create temp table v76_groups (entry_id bigint not null, group_definition_pl text not null,
                              members bigint[] not null);
insert into v76_groups (entry_id, group_definition_pl, members) values
    (2761, $d76$Przymiotnik dzierżawczy od słowa mamka - należący do osoby tak nazwanej, właściwy dla niej.$d76$, '{3161,42516,42517,46835}'::bigint[]),
    (8858, $d76$U ludzi: stan, w którym pojawia się zakłócenie toku myślenia lub uporczywe powtarzanie pewnego typu myśli, wywołane trudnym do rozwiązania problemem.$d76$, '{10100,42206,46829}'::bigint[]),
    (36991, $d76$U ludzi: stan, w którym pojawia się zakłócenie toku myślenia lub uporczywe powtarzanie pewnego typu myśli, wywołane trudnym do rozwiązania problemem.$d76$, '{10100,42206,46829}'::bigint[]),
    (18784, $d76$Nieprzyjazne uczucie względem kogoś.$d76$, '{21283,31338,46698}'::bigint[]);
;

create temp table v76_here as
select count(distinct d.sense_id) as listed_here from v76_senses d
  join public.localized_text lt on lt.owner_table='sense' and lt.field='definition' and lt.owner_id = d.sense_id;

create temp table v76_state as
select (select count(*) from public.localized_text)   as texts,
       (select count(*) from public.sense)            as senses,
       (select count(*) from public.meaning)          as meanings,
       (select count(*) from public.translation)      as answers,
       (select count(*) from public.example)          as examples,
       (select count(*) from public.quote)            as quotes;

-- the class, counted the way the audit counts it (the v67…v75 function)
create function v76_class(out groups bigint, out pairs bigint) language sql as
$$select count(*) , coalesce(sum(array_length(s,1) * (array_length(s,1)-1) / 2),0)
    from (select m.entry_id, lt.content, array_agg(distinct lt.owner_id) as s
            from public.localized_text lt join public.meaning m on m.sense_id = lt.owner_id
           where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
           group by 1,2 having count(distinct lt.owner_id) >= 2) g$$;

-- ---------------------------------------------------------------------------
-- 1. before: the groups are really there exactly as measured, and the drafts are really new
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    select count(*) into c from v76_senses;
    if c <> 7 then raise exception 'v76: % senses listed, expected 7', c; end if;

    if (select listed_here from v76_here) = 0 then
        raise notice 'v76: no listed sense here — unseeded schema, nothing to re-word';
        return;
    end if;
    if (select listed_here from v76_here) <> 7 then
        raise exception 'v76: only % of the 7 senses are here — the corpus is not the one the class snapshot measured',
            (select listed_here from v76_here);
    end if;

    -- each sense states exactly the text the sheet read, once
    select count(*) into c from v76_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl) <> 1;
    if c <> 0 then raise exception 'v76: % senses do not state the text the sheet read', c; end if;

    -- every named group claims exactly its listed member set inside that article — no more, no less
    select count(*) into c from v76_groups gr
      where ((select array_agg(distinct m.sense_id order by m.sense_id)
                from public.meaning m
                join public.localized_text l on l.owner_table='sense' and l.field='definition'
                     and l.language='pl' and l.owner_id = m.sense_id and l.content = gr.group_definition_pl
               where m.entry_id = gr.entry_id)
             ::bigint[]) is distinct from gr.members;
    if c <> 0 then raise exception 'v76: % groups do not claim exactly the member sets that were measured', c; end if;

    -- and every listed sense belongs to the group named under its article
    select count(*) into c from v76_senses d
      where not exists (select 1 from v76_groups gr
                         where d.sense_id = any (gr.members)
                           and gr.group_definition_pl = d.old_definition_pl
                           and exists (select 1 from public.meaning m
                                        where m.sense_id = d.sense_id and m.entry_id = gr.entry_id));
    if c <> 0 then raise exception 'v76: % re-worded senses are not members of any measured group', c; end if;

    -- no draft is a text that already exists anywhere, and no two drafts are alike
    select count(*) into c from v76_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.content = d.new_definition_pl);
    if c <> 0 then raise exception 'v76: % drafts repeat a definition text that already exists', c; end if;
    select count(*) into c from (select new_definition_pl from v76_senses group by 1 having count(*) > 1) dup;
    if c <> 0 then raise exception 'v76: % draft texts repeat inside this batch', c; end if;

    -- the class as measured
    select groups, pairs into g, p from v76_class();
    if g <> 207 or p <> 224 then raise exception 'v76: class is % groups / % pairs, expected 207 / 224', g, p; end if;
end
$do$;

do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v76_here) = 0 then return; end if;
    if (select texts from v76_state) <> 121233 or (select senses from v76_state) <> 44053
       or (select meanings from v76_state) <> 46280 or (select answers from v76_state) <> 184549 then
        raise exception 'v76: the corpus counts are not the measured ones — % texts / % senses / % meanings / % answers',
            (select texts from v76_state), (select senses from v76_state),
            (select meanings from v76_state), (select answers from v76_state);
    end if;
    raise notice 'v76: 15 pairs measured as ruled (three groups worded apart, two groups held); class at 207 groups / 224 pairs';
end
$do$;

-- ---------------------------------------------------------------------------
-- 2. the re-wording: each text is replaced only where the measured old text stands
-- ---------------------------------------------------------------------------
update public.localized_text lt
   set content = d.new_definition_pl
  from v76_senses d
  where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
    and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl;

-- ---------------------------------------------------------------------------
-- 3. after: every group member not re-worded keeps the text, the rest state their own, nothing else moved
-- ---------------------------------------------------------------------------
do $do$
declare c bigint; g bigint; p bigint;
begin
    if (select listed_here from v76_here) = 0 then
        raise notice 'v76: unseeded schema — nothing was re-worded, guards stand down';
        return;
    end if;

    select count(*) into c from v76_senses d
      where (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = d.sense_id and lt.content = d.new_definition_pl) <> 1;
    if c <> 0 then raise exception 'v76: % senses do not state their measured new text', c; end if;
    select count(*) into c from v76_senses d
      where exists (select 1 from public.localized_text lt
                     where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                       and lt.owner_id = d.sense_id and lt.content = d.old_definition_pl);
    if c <> 0 then raise exception 'v76: % senses still state the group text', c; end if;

    -- the keepers — group members not listed for re-wording — still state the group text, once,
    -- in every article whose group named them
    select count(*) into c from v76_groups gr, unnest(gr.members) as keeper
      where keeper not in (select sense_id from v76_senses)
        and (select count(*) from public.localized_text lt
              where lt.owner_table='sense' and lt.field='definition' and lt.language='pl'
                and lt.owner_id = keeper and lt.content = gr.group_definition_pl) <> 1;
    if c <> 0 then raise exception 'v76: % keepers lost the text the evidence supports', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v76_state) then
        raise exception 'v76: % text rows, expected the measured count unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v76_state) then raise exception 'v76: % senses, unchanged expected', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v76_state) then raise exception 'v76: % meaning rows, unchanged expected', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v76_state) then raise exception 'v76: % answer rows, unchanged expected', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v76_state) then raise exception 'v76: % example rows, unchanged expected', c; end if;
    select count(*) into c from public.quote;
    if c <> (select quotes from v76_state) then raise exception 'v76: % quote rows, unchanged expected', c; end if;

    select groups, pairs into g, p from v76_class();
    if g <> 203 or p <> 209 then
        raise exception 'v76: class is % groups / % pairs, expected 203 / 209', g, p;
    end if;
    raise notice 'v76: applied and verified: seven senses in three groups worded from their own answers, fifteen pairs and four groups gone, keepers byte-untouched, class 203 groups / 209 pairs, all counts unchanged';
end
$do$;
