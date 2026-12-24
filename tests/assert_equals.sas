/* Writes an ERROR line when values differ. run_tests.sh scans the log for it. */
%macro assert_equals(actual=, expected=, msg=);
  %if %superq(actual) = %superq(expected) %then %put NOTE: [PASS] &msg;
  %else %put ERROR: [FAIL] &msg (expected=&expected actual=&actual);
%mend assert_equals;
