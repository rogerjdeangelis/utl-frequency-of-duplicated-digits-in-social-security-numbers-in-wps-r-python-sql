/* jenner-check bundle: t001_dup_digit_freq_sql
 *
 * Derived from utl-frequency-of-duplicated-digits-in-social-security-numbers-
 * in-wps-r-python-sql.sas (solution 1, "wps sql") in this repo.
 *
 * The repo's frequency-of-duplicated-digits problem: given a 9-digit number
 * (like a SSN with the dashes removed) split into columns d1-d9, count how
 * many digit positions are duplicates (e.g. '003327807' -> 003377 has 7
 * duplicated-position digits), then tabulate how many records fall into each
 * dup-count bucket (the DUP COUNT / NUM RECS table in the repo's own ASCII
 * diagram).
 *
 * Substitutions applied to make this runnable standalone on Jenner:
 *   - libname sd1 'd:/sd1' (a hardcoded Windows path) -> plain WORK tables;
 *     the original script only ever writes into that libref and never reads
 *     anything pre-existing from it, so WORK is a faithful stand-in.
 *   - %array/%do_over/%utl_varlist (author's personal macro library, not
 *     shipped in this repo) -> the UNION ALL pivot they generate over d1-d9
 *     is unrolled here literally. This is exactly what %do_over(_vr,
 *     phrase=%str(select rec ,? as digit from sd1.have),between=union all)
 *     expands to for the 9 columns in this repo's data.
 *   - %utl_submit_wps64x(resolve('...')) (a WPS cross-engine submit wrapper)
 *     -> the PROC SQL body inside it is lifted out and run directly; the sql
 *     itself is untouched from the source file.
 *
 * The R and Python variants (solutions 2 and 3 in the same source file) call
 * proc r / proc python bridges with sqldf/pandasql and a machine-local SQLite
 * extension path, which aren't reproducible outside the author's own R/Python
 * install -- they aren't part of this bundle. This SQL solution is the same
 * algorithm and is fully self-contained.
 *
 * Sample size: the source generates 100 records (900 rows once pivoted long
 * over d1-d9). We ship 10 records here (90 pivoted rows) instead of 100,
 * purely to stay under this bundle's captured-run row budget -- the pivot,
 * dup-count, and aggregation logic are byte-identical to the source query.
 */

data have;
  retain rec .;
  array vs d1-d9;

  do rec=1 to 10;
    do over vs;
       vs = int(10*uniform(1234));
    end;
    output;
  end;

stop;
run;quit;

proc sql;
  create
     table havXpo as
  select rec ,d1 as digit from have
  union all
  select rec ,d2 as digit from have
  union all
  select rec ,d3 as digit from have
  union all
  select rec ,d4 as digit from have
  union all
  select rec ,d5 as digit from have
  union all
  select rec ,d6 as digit from have
  union all
  select rec ,d7 as digit from have
  union all
  select rec ,d8 as digit from have
  union all
  select rec ,d9 as digit from have
  order
      by rec, digit
;quit;

proc sql;
  create
     table want as
  select
     dupSum
    ,count(dupSum) as dupCnt
  from (
     select
        rec
       ,sum(dupPerRec) as dupSum
     from (
        select
           rec
          ,count(*) as dupPerRec
        from
           havXpo
        group
           by rec, digit
        having
           count(digit) > 1 )
     group
        by rec )
  group
     by dupSum
;quit;

proc print data=want;
run;quit;

proc print data=have;
run;
