/* Counts rows where VAR is missing and returns the count in a global macro variable. */
%macro dq_count_missing(data=, var=, outvar=dq_missing);
  %global &outvar;
  proc sql noprint;
    select count(*) into :&outvar trimmed
    from &data
    where missing(&var);
  quit;
%mend dq_count_missing;
