/* Used by CI and by deployed batch jobs.
   SAS_PROJECT_ROOT is set by the calling script, so no path is hard-coded. */
%let project_root = %sysget(SAS_PROJECT_ROOT);
options insert=(sasautos="&project_root./sas/macros");
