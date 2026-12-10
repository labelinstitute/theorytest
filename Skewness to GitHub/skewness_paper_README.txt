README

Replication Package

This replication package accompanies the manuscript “Skewness Seeking in
a Dynamic Portfolio Choice Experiment” and contains the data and Stata
code required to reproduce all empirical results reported in the
manuscript.

The replication package consists of a single Stata dataset
(skewness_paper_data.dta) and a Stata do-file (skewness_paper_code.do).
The dataset contains the experimental data used in the analyses, with
each observation corresponding to a single period within an investment
cycle for a given subject, as described in the manuscript. The do-file
reproduces all empirical results reported in the manuscript.

To run the replication, place both files in the same directory, set
Stata’s working directory to that directory, and execute the do-file.
The do-file automatically creates a Graphs subdirectory, where all
figures generated during the replication are saved.

The replication code is organized to follow the structure of the
manuscript as closely as possible. Results are generated in
approximately the same order in which they are presented in the
manuscript, and comments throughout the code identify the corresponding
figures, tables, and empirical results being reproduced.

The replication code requires the user-written Stata package egenmore,
available from the SSC Archive. If it is not already installed, it can
be installed by executing:

    ssc install egenmore

Because the replication code was developed using an older version of
Stata, minor differences in graph formatting (e.g., fonts, spacing, or
line styles) may occur when the code is executed in more recent
versions. These differences are purely cosmetic and do not affect the
underlying empirical results.

The table below describes the original variables used by the replication
code. Additional variables generated during the replication process are
described in the subsequent section.

Original Variables

  ---------------------------------------------------------------------
  Variable                      Description
  ----------------------------- ---------------------------------------
  session                       Experimental session in which the
                                subject participated.

  part                          Experimental treatment (1 = NoBet, 2 =
                                Bet, 3 = Bet&Box).

  path                          Investment path (cycle).

  eid                           Unique subject identifier.

  period                        Decision period within a path (1–10).

  play                          Sequential decision number; used as the
                                panel time variable.

  active                        Indicator that the portfolio allocation
                                slider was activated.

  w                             Wealth available to be invested in the
                                current period.

  risky                         Amount invested in the risky asset.

  safe                          Amount invested in the safe asset.

  prisky                        Fraction of wealth invested in the
                                risky asset.

  psafe                         Fraction of wealth invested in the safe
                                asset.

  buybet                        Indicator equal to 1 if the subject
                                purchased the skewed bet in the current
                                period.

  betwin                        Indicator equal to 1 if the skewed bet
                                purchased in the current period won.

  boxview                       Feedback box opened (minimum, average,
                                maximum, or none).

  see                           Value revealed after opening a feedback
                                box.

  mu                            Expected return of the risky asset.

  r                             Return of the safe asset.

  var                           Variance of the risky asset return.
  ---------------------------------------------------------------------

Generated Variables

The replication code generates a number of additional variables during
the replication process. The principal generated variables used in the
analyses are summarized below.

  ---------------------------------------------------------------------
  Variable(s)                        Description
  ---------------------------------- ----------------------------------
  mpf, sdpf                          Mean and standard deviation of the
                                     subject’s portfolio allocation in
                                     a given period.

  pr_m1, pr_m2, pr_m3, pr_m23        Mean fraction of wealth invested
                                     in the risky asset by each subject
                                     in the NoBet, Bet, Bet&Box, and
                                     combined Bet and Bet&Box
                                     treatments, respectively.

  wpcgr, wpcgr_pt, wqnl              Wealth quintile indicators based
                                     on the overall wealth
                                     distribution, the
                                     treatment-specific wealth
                                     distributions, and all wealth
                                     observations, respectively, as
                                     described in the manuscript.

  b_type3                            Classification of subjects into
                                     betting-behavior groups G1–G3, as
                                     described in the manuscript.

  n_id_b, n_id_pt, b_pt, af_pt,      Subject-, treatment-, and
  bf_pt, b_pth, af_pth, bf_pth       path-level measures summarizing
                                     betting behavior, including the
                                     number of bets purchased, the
                                     number of opportunities to
                                     purchase a bet (i.e., when the bet
                                     was affordable), and the
                                     corresponding betting frequencies.

  nobet, nobet2, nobet3              Indicators identifying subjects
                                     who never purchased a bet. nobet
                                     refers to both betting treatments
                                     combined, while nobet2 and nobet3
                                     refer to the Bet and Bet&Box
                                     treatments, respectively.

  lead                               Indicator identifying whether,
                                     after opening a feedback box, the
                                     subject was leading (lead = 1) or
                                     lagging (lead = 0), as described
                                     in the manuscript.

  no_boxi, mini, avgi, maxi          Indicators identifying whether the
                                     subject opened no feedback box or
                                     opened the minimum, average, or
                                     maximum feedback box,
                                     respectively.

  per10                              Indicator variable equal to 1 for
                                     observations in period 10 and 0
                                     otherwise.
  ---------------------------------------------------------------------

Note: The replication code generates additional variables beyond those
listed above. Only the principal generated variables used in the
analyses are documented here. Additional generated variables are either
auxiliary variables used in intermediate analytical steps, variables
that are generated but not ultimately used in the analyses reported in
the manuscript, or temporary variables created solely to facilitate
intermediate computations or produce individual figures and tables.
Where appropriate, the Stata code itself contains additional comments
describing intermediate computations.
