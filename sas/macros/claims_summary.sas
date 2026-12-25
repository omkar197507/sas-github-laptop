/* Number of claims and total amount per line of business. Rows without a claim ID are excluded. */
%macro claims_summary(in=, out=);
  proc sql;
    create table &out as
    select line_of_business,
           count(*)          as claim_count,
           sum(claim_amount) as total_amount format=comma18.2,
           mean(claim_amount) as average_amount format=comma18.2
    from &in
    where not missing(claim_id)
    group by line_of_business
    order by line_of_business;
  quit;
%mend claims_summary;
