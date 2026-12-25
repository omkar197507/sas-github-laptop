options append=(sasautos="tests");

data work.t_claims;
  infile datalines dsd truncover;
  input claim_id :$10. line_of_business :$20. claim_amount;
  datalines;
C001,Motor,100
C002,Motor,50
C003,Property,10
,Property,999
;
run;

%dq_count_missing(data=work.t_claims, var=claim_id, outvar=t_missing)
%assert_equals(actual=&t_missing, expected=1, msg=one row has no claim ID)

%claims_summary(in=work.t_claims, out=work.t_out)

proc sql noprint;
  select count(*) into :t_rows trimmed from work.t_out;
  select total_amount format=best12. into :t_motor trimmed
    from work.t_out where line_of_business = 'Motor';
  select total_amount format=best12. into :t_property trimmed
    from work.t_out where line_of_business = 'Property';
  select average_amount format=best12. into :t_average trimmed
    from work.t_out where line_of_business = 'Motor';  
quit;

%assert_equals(actual=&t_rows, expected=2, msg=two lines of business)
%assert_equals(actual=&t_motor, expected=150, msg=Motor total)
%assert_equals(actual=&t_property, expected=10, msg=Property total excludes the row without an ID)
%assert_equals(actual=&t_average, expected=75, msg=Motor average)
%put NOTE: [TEST COMPLETE];
