-- `kòwôlëczk` 46414: one definition row re-worded. V1_0_60 (D41) put here „Sittella, ptak australijski z
-- rodzaju Daphoenositta; nazwa polska, bez związku z kowalem.“ — that states only the bird, which is what three
-- of this sense's four answer rows say (`de:Sittella (Vogel)`, `en:sittella (Australian bird, Daphoenositta)`,
-- `uk:сителла (птах)`), but its Polish row says `pl:kowaliczek` — the little blacksmith, an apprentice at the
-- forge — and its sibling 1726 is the one that answers `pl:kowalczyk` („Schmiedelehrling; Schmiedesohn“,
-- `uk:учень коваля; син коваля` — son/apprentice). So the two senses are separated by the Polish form
-- (kowalczyk vs kowaliczek), and the bird is a third thing this sense's answers name. The sheet's corrected
-- draft, which is what this file writes:
--   Zdrobnienie od kòwôl: kowalek, terminator u kowala; w polszczyźnie także nazwa ptaka australijskiego (sittella, Daphoenositta), którą odpowiadają jego tłumaczenia.
--
-- Why a separate file: V1_0_60 was already applied on production (kas-db 1.0.60) when the row's wording was
-- corrected, and amending an applied migration would change its Flyway checksum. So the correction is its own
-- guarded file, matched by the sense and the exact text V1_0_60 wrote — never by row id — and it touches one row.

create temp table v61_def (sense_id bigint primary key, old_text text not null, new_text text not null);
insert into v61_def (sense_id, old_text, new_text) values
    (46414, $d61$Sittella, ptak australijski z rodzaju Daphoenositta; nazwa polska, bez związku z kowalem.$d61$, $d61$Zdrobnienie od kòwôl: kowalek, terminator u kowala; w polszczyźnie także nazwa ptaka australijskiego (sittella, Daphoenositta), którą odpowiadają jego tłumaczenia.$d61$);

create temp table p61_here as
select count(*) as listed_here from v61_def d join public.sense s on s.id = d.sense_id;

do $do$
declare c bigint;
begin
    select count(*) into c from v61_def;
    if c <> 1 then raise exception 'v61: % re-wordings, expected exactly 1', c; end if;

    -- an unseeded schema (CI, a spec's Testcontainers database) does not hold this sense
    if (select listed_here from p61_here) = 0 then return; end if;

    -- the sense is here, states exactly one Polish definition, and states exactly what V1_0_60 wrote
    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.owner_id = 46414 and lt.field = 'definition'
        and lt.language = 'pl' and lt.content = (select old_text from v61_def);
    if c <> 1 then raise exception 'v61: % rows state the text V1_0_60 wrote for sense 46414, expected 1', c; end if;
    select count(*) into c from (
        select lt.owner_id from public.localized_text lt
         where lt.owner_table = 'sense' and lt.owner_id = 46414 and lt.field = 'definition'
         group by 1 having count(*) <> 1) x;
    if c <> 0 then raise exception 'v61: sense 46414 states % definition rows, expected exactly 1', c; end if;
    raise notice 'v61: sense 46414 verified against the live row V1_0_60 wrote';
end
$do$;

create temp table v61_state as
select (select count(*) from public.localized_text)                     as texts,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition')          as defs,
       (select count(*) from public.translation)                        as answers,
       (select count(*) from public.example)                            as examples,
       (select count(*) from public."quote")                            as quotes,
       (select count(*) from public.sense)                              as senses,
       (select count(*) from public.meaning)                            as meanings,
       (select count(*) from public.localized_text
         where owner_table = 'sense' and field = 'definition'
           and content like 'Zdrobnienie od%')                          as crossref_defs,
       (select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language
                              || '/' || lt.content, ',' order by lt.id))
          from public.localized_text lt
         where not (lt.owner_table = 'sense' and lt.field = 'definition' and lt.owner_id = 46414)) as untouched_texts;

update public.localized_text lt
   set content = d.new_text
  from v61_def d
 where lt.owner_table = 'sense' and lt.owner_id = d.sense_id
   and lt.field = 'definition' and lt.language = 'pl' and lt.content = d.old_text;

do $do$
declare c bigint; h text;
begin
    if (select listed_here from p61_here) = 0 then return; end if;

    select count(*) into c from public.localized_text lt
      where lt.owner_table = 'sense' and lt.owner_id = 46414 and lt.field = 'definition'
        and lt.language = 'pl' and lt.content = (select new_text from v61_def);
    if c <> 1 then raise exception 'v61: % rows state the approved wording for sense 46414, expected 1', c; end if;

    select count(*) into c from public.localized_text;
    if c <> (select texts from v61_state) then raise exception 'v61: % text rows, expected unchanged', c; end if;
    select count(*) into c from public.localized_text where owner_table = 'sense' and field = 'definition';
    if c <> (select defs from v61_state) then raise exception 'v61: % definition rows, expected unchanged', c; end if;
    select count(*) into c from public.translation;
    if c <> (select answers from v61_state) then raise exception 'v61: % answer rows, expected unchanged', c; end if;
    select count(*) into c from public.example;
    if c <> (select examples from v61_state) then raise exception 'v61: % example rows, expected unchanged', c; end if;
    select count(*) into c from public."quote";
    if c <> (select quotes from v61_state) then raise exception 'v61: % quotation rows, expected unchanged', c; end if;
    select count(*) into c from public.sense;
    if c <> (select senses from v61_state) then raise exception 'v61: % senses, expected unchanged', c; end if;
    select count(*) into c from public.meaning;
    if c <> (select meanings from v61_state) then raise exception 'v61: % meaning rows, expected unchanged', c; end if;

    -- the class grows by exactly one: V1_0_60's text for this row („Sittella, ptak australijski…") did not
    -- begin with `Zdrobnienie od`, the corrected one does, so the count of definitions matching that prefix goes
    -- up by 1 and nothing else moves. (The V1_0_60 guard tested exact old texts, not this prefix, which is why
    -- that file passed while its own loudness figure counted 54 of 55 rows matching it.)
    select count(*) into c from public.localized_text
      where owner_table = 'sense' and field = 'definition' and content like 'Zdrobnienie od%';
    if c <> (select crossref_defs + 1 from v61_state) then
        raise exception 'v61: % cross-reference definitions, expected the before-count + 1', c;
    end if;

    select md5(string_agg(lt.owner_table || '/' || lt.owner_id || '/' || lt.field || '/' || lt.language
                          || '/' || lt.content, ',' order by lt.id))
      into h
      from public.localized_text lt
     where not (lt.owner_table = 'sense' and lt.field = 'definition' and lt.owner_id = 46414);
    if h is distinct from (select untouched_texts from v61_state) then
        raise exception 'v61: some localized_text row outside sense 46414 changed — this file re-words one definition';
    end if;
    raise notice 'v61: kowaleczk 46414 re-worded to what its own answer rows state; every other text row byte-for-byte unchanged';
end
$do$;
