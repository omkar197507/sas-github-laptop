/* POC batch program. Sample data stands in for the real source table. */
data work.claims;
  infile datalines dsd truncover;
  input claim_id :$10. line_of_business :$20. claim_amount;
  datalines;
C001,Motor,1200.50
C002,Motor,300.00
C003,Property,5400.00
,Property,99.00
;
run;

%dq_count_missing(data=work.claims, var=claim_id)
%put NOTE: Rows without a claim ID: &dq_missing;

%claims_summary(in=work.claims, out=work.claims_summary)

proc print data=work.claims_summary noobs;
run;
