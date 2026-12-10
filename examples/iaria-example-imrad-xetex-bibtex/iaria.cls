%# Copyright (c) 2023-2026 Christoph P. Neumann

% !TeX spellcheck = en-US
% LTeX: language=en-US
% !TeX encoding = utf8
% !TeX program = pdflatex / xelatex / lualatex
% !BIB program = biber (default) / bibtex (class option `bibtex`)

% DISCLAIMER: The class is engine-agnostic and selects the font stack per
% engine. The default bibliography stack is biblatex with the biber backend:
% because the required IARIA bibliography configuration can only be expressed
% when the biblatex package is loaded, biblatex/biber is hard-coded by default.
% The `bibtex` class option disables biblatex so that classic BibTeX can be
% used instead. In that mode the IARIA citation formatting is only a best
% effort, because IEEEtran.bst then controls the reference layout.
% The class is opinionated on purpose: the default configuration is the one
% that reproduces the IARIA rules most faithfully.
% 
% I also had to decide whether to hardcode required usage of IEEEtran
% "conference" option into my class. I decided against it.
% Thus, it is required to use IARIA class like this:
% \documentclass[conference]{iaria}.
% The iaria class passes all class options (like "conference") to IEEEtran.
% The reasoning: There might be a future use case (speculatively) to pass
% IEEEtran options like "a4paper", for IARIA purposes (?)
% For now, IARIA requires IEEE "conference" option, only.

\NeedsTeXFormat{LaTeX2e}

\ProvidesClass{iaria}[2026/12/10 IARIA template v0.13.0]

% Define marker counter for options (counter are global in latex):
\newcounter{iaria@subfigtracker}
\newcounter{iaria@subcaptiontracker}
\newcounter{iaria@pbalancetracker}
\newcounter{iaria@flushendtracker}
\newcounter{iaria@doubleblindtracker}

% Bibliography backend. The class defaults to biblatex/biber. The `bibtex`
% class option disables biblatex so that authors can use classic BibTeX.
\newif\ifiariabiblatex
\iariabiblatextrue

% Declare options:

\DeclareOption{subfig}{
  \setcounter{iaria@subfigtracker}{1}
  \typeout{iaria class: subfig option is set (use subfloat command).}
}
\DeclareOption{subcaption}{
  \setcounter{iaria@subcaptiontracker}{1}
  \typeout{iaria class: subcaption option is set (use subfigure command).}
}

% IEEE option onecolumn will be ignored
\DeclareOption{onecolumn}{\OptionNotUsed}

\DeclareOption{pbalance}{
  \setcounter{iaria@pbalancetracker}{1}
  \typeout{iaria class: pbalance option is set.}
}
\DeclareOption{flushend}{
  \setcounter{iaria@flushendtracker}{1}
  \typeout{iaria class: flushend option is set.}
}

\DeclareOption{double-blind}{
  \setcounter{iaria@doubleblindtracker}{1}
  \typeout{iaria class: double-blind option is set.}
}
% synonymous:
\DeclareOption{doubleblind}{\ExecuteOptions{double-blind}}
\DeclareOption{anonymous}{\ExecuteOptions{double-blind}}

% Classic BibTeX mode (no biblatex/biber):
\DeclareOption{bibtex}{%
  \iariabiblatexfalse
  \typeout{iaria class: bibtex option is set (biblatex/biber disabled).}
}

% We'll pass any document class options along to the underlying class
% (required IEEE options: conference! For IARIA purposes.)
\DeclareOption*{%
  \PassOptionsToClass{\CurrentOption}{IEEEtran}
}

% Now we'll execute any options passed in
\ProcessOptions\relax

% Instead of defining each and every little detail
% required to create a new document class,
% you can base your class on an existing document class.
% IEEEtran hard-codes the Type 1 families ptm/phv/pcr and calls
% \normalfont\selectfont while the class is loaded. Under the Unicode engines
% the TU encoding has no shapes for those families, which produces four
% harmless "Font shape `TU/ptm/...' undefined" warnings before any class code
% can install the OpenType fonts. Filter exactly those load-time warnings and
% discard the accumulated substitution marker; later genuine substitutions are
% reported as usual.
\RequirePackage{iftex}
\ifPDFTeX\else
  \RequirePackage{silence}
  \WarningFilter{latexfont}{Font shape `TU/ptm/}
  \WarningFilter{latexfont}{Font shape `TU/phv/}
  \WarningFilter{latexfont}{Font shape `TU/pcr/}
\fi
\LoadClass{IEEEtran}
\ifPDFTeX\else
  \DeactivateWarningFilters
  \makeatletter\let\@defaultsubs\relax\makeatother
\fi

% Now paste your code from the preamble here.
% Replace \usepackage with \RequirePackage.
% (The syntax for both commands is the same.)

% --------------------------------------------------
% Font configuration: pdfTeX, XeTeX and LuaTeX
% --------------------------------------------------
% The IARIA look is based on Times (not CM/lmodern). All branches therefore
% select a scalable Times-compatible family with extended glyph coverage and a
% matching mathematical font. Because the text font is scalable, lmodern is no
% longer required for microtype font expansion.
\ifPDFTeX
  % pdfTeX: Times-compatible Type 1 fonts.
  \RequirePackage{tgtermes}
  \RequirePackage{newtxmath}

  % inputenc must be loaded before biblatex
  \RequirePackage[utf8]{inputenc}

  % https://tex.stackexchange.com/questions/664
  % /why-should-i-use-RequirePackaget1fontenc
  % Has to be loaded AFTER any font packages.
  % See https://tex.stackexchange.com/a/2869/9075.
  \RequirePackage[T1]{fontenc}
\else
  % XeTeX / LuaTeX: OpenType fonts.
  \RequirePackage{fontspec}
  \setmainfont{TeX Gyre Termes}[Ligatures=TeX]
  \setsansfont{TeX Gyre Heros}[Ligatures=TeX]
  \setmonofont{TeX Gyre Cursor}[Ligatures=NoCommon]
  \RequirePackage{unicode-math}
  \setmathfont{TeX Gyre Termes Math}
\fi

\RequirePackage{graphicx}
\RequirePackage{xcolor}

\RequirePackage{url}
\RequirePackage{orcidlink}
\RequirePackage{hyperref}
\hypersetup{hidelinks,unicode}

\ifiariabiblatex
% For cite compression: activated by citestyle, which
% must be given at package load time, and is NOT supported
% later on by \ExecuteBibliographyOptions
\RequirePackage[
  style=ieee,
  citestyle=ieee-comp, % by default, activate cite compression
  backend=biber
]{biblatex}
% TODO: numeric-comp results in "[7-9]" and ieee-comp in "[7]-[9]". IARIA requires IEEE-style cite compression, i.e., ieee-comp!
% However, ieee-comp is relatively new! From the perspective of Overleaf, it is only available with Overlead TeXlive 2025 as compiler setting. If you need a lower texlive version, for whichever reason, downgrade to numeric-comp, and usually you will still get it accepted (but then, also use \multiciterangedelim, below)

% Diferring from IEEE, IARIA requires 
%   in bibliography: 6+ authors as first author et al.
%   in \citeauthor: any case of et al. with just first author et al.
% as preamble options of biblatex that may be given after load-time:
\ExecuteBibliographyOptions{
  defernumbers=true,
  hyperref,
  maxnames=5,
  minnames=1,
  maxcitenames=2,
  mincitenames=1,
  %%% IARIA requires format for "Accessed: " dates in YYYY-MM-DD
  %urldate=iso8601, % DEPRECATED, use iso
  urldate=iso, % iso requires also seconds=true
  seconds=true
}

% Due to applied option defernumbers=true:
% Prevent citations in the references are being numbered as '0' in ArXiv
% https://tex.stackexchange.com/questions/463556
% /all-the-citations-in-the-references-are-being-numbered-as-0-in-arxiv-while-upl
\makeatletter
\let\blx@rerun@biber\relax
\makeatother

% When using multiple citation keys in the same \cite command,
% change IEEEtran "[1], [5], [7]" to IARIA-required "[1][5][7]":
%\renewcommand*{\multicitedelim}{][} % for numeric-comp
\renewcommand*{\multicitedelim}{}    % for ieee-comp
%\renewcommand*{\multiciterangedelim}{]--[} % only required for numeric-comp, not for ieee-comp

\renewcommand*{\bibfont}{\small}

% Zotero generates wrong language fields with wrong "en"
% instead of correct "english" option, thus, despite
% default biblatex clearlang, the "en" will incorrectly
% be printed out, even in english papers.
% Make "en" equivalent to "english" and/or its derivatives:
\DeclareRedundantLanguages{en}{english,american,british,
  canadian,australian,newzealand,USenglish,UKenglish}

% Diferring from IEEE, IARIA requires, for ONLINE entries,
% no point but a comma between author and title:
% For style=ieee
\DeclareBibliographyDriver{online}{%
  \usebibmacro{bibindex}%
  \usebibmacro{begentry}%
  \usebibmacro{author/editor+others/translator+others}
  \setunit{\labelnamepunct}\newblock
  \usebibmacro{title}%
  \newunit
  \printlist{language}%
  \newunit\newblock
  \usebibmacro{byauthor}%
  \newunit\newblock
  \usebibmacro{byeditor+others}%
  \newunit\newblock
  \printfield{version}%
  \newunit
  \printfield{note}%
  \newunit\newblock
  \printlist{organization}
  \newunit\newblock
  \usebibmacro{date}%
  \newunit\newblock
  \iftoggle{bbx:eprint}
  {\usebibmacro{eprint}}
  {}%
  \newunit\newblock
  \usebibmacro{url+urldate}%
  \newunit\newblock
  \usebibmacro{addendum+pubstate}%
  \setunit{\bibpagerefpunct}\newblock
  \usebibmacro{pageref}%
  \usebibmacro{finentry}}

\else
% --------------------------------------------------
% Classic BibTeX mode (class option `bibtex`): no biblatex.
% --------------------------------------------------
% Use \bibliographystyle{IEEEtran} and \bibliography{...} in the document.
% The IARIA citation formatting is only a best effort in this mode: the
% reference layout, online-entry punctuation, access dates, name truncation
% and citation delimiters are controlled by IEEEtran.bst and the IEEEtran
% bibliography environment, not by this class.
%
% The biblatex-only commands must not be (pre)defined here: a document may
% load biblatex itself, and biblatex refuses to define commands that already
% exist. In particular, the iaria-lite wrapper loads this class in `bibtex`
% mode and leaves the bibliography stack entirely to the author. Helpful
% errors are therefore installed at \begin{document} and only when biblatex
% has not been loaded by then, so they never block a document-supplied
% bibliography package.
% NOTE: Keep a local \makeatletter context around the hook so the
% @-containing tests are tokenized as control sequences even when this class
% is loaded through the iaria-lite wrapper.
\makeatletter
\AtBeginDocument{%
  \@ifpackageloaded{biblatex}{}{%
    \providecommand{\addbibresource}[1]{%
      \ClassError{iaria}%
        {The \string\addbibresource\space command requires the default biblatex/biber backend}%
        {Remove the `bibtex' class option, load biblatex yourself, or use \string\bibliography\space instead.}%
    }%
    \providecommand{\printbibliography}[1][]{%
      \ClassError{iaria}%
        {The \string\printbibliography\space command requires the default biblatex/biber backend}%
        {Remove the `bibtex' class option, load biblatex yourself, or use \string\bibliography\space instead.}%
    }%
    \providecommand{\ExecuteBibliographyOptions}[1]{%
      \ClassError{iaria}%
        {The \string\ExecuteBibliographyOptions\space command requires the default biblatex/biber backend}%
        {Remove the `bibtex' class option, load biblatex yourself, or configure IEEEtran.bst with \string\bibliographystyle.}%
    }%
  }%
}
\makeatother
\fi

\makeatletter
% Diferring from IEEE, IARIA requires non-abbreviated references:
\renewcommand{\fnum@figure}{Figure~\thefigure}
% Diferring from IEEE, IARIA requires 14 point bold Times for the title
\renewcommand{\title}[1]{\renewcommand{\@title}{\bfseries\Large #1}}
% Diferring from IEEE, IARIA requires "Keywords" instead of "Index Terms":
\renewcommand\IEEEkeywordsname{Keywords}
\makeatother

\RequirePackage{xpatch}
% Diferring from IEEE, IARIA requires a hyphen after "Keywords"
% instead of an  emdash:
\xpatchcmd\IEEEkeywords{---}{-}{}{}

% Diferring from IEEE, IARIA requires also the keywords in Italic
% (and Bold)(and lower case!):
\let\oldIEEEkeywords\IEEEkeywords
\def\IEEEkeywords{\oldIEEEkeywords\itshape\ignorespaces}

\makeatletter
\renewcommand{\IEEEauthorblockN}[1]{%
% copied from IEEEtran.cls:
    \relax\@IEEEauthorblockNstyle% set the default text style
    \gdef\@IEEEauthorblockXinterlinespace{0pt}% disable strut for spacer row
    \if@IEEEprevauthorblockincol\expandafter\@IEEEauthorblockNtopspaceline\fi
    \global\@IEEEprevauthorblockincoltrue% we now have a block in this column
    \gdef\@IEEEauthorblockXinterlinespace{\@IEEEauthorblockNinterlinespace}%
    \large
    #1%
    \crcr}
\makeatother

% IARIA requires to bring the table caption
% in the same line as label "TABLE I"
\RequirePackage{etoolbox}
\makeatletter
\patchcmd{\@makecaption}
  {\\}
  {.\ }
  {}
  {}
\makeatother

% caption is compatible with babel that intervenes with tablename
\RequirePackage{caption}
% IARIA requires table caption to be
% above, centered, with upper case label ('TABLE'), and small caps text.
% (note that the caption package is only controlling the look & feel of the captions,
%  it does not control the placement of the captions.)
\captionsetup[table]{
  style=base,
  name=TABLE,
  position=auto, % position option is NOT about forcing the label above/below, but ONLY about spacing!
  justification=centering,
  labelsep=period,
  textfont={footnotesize, sc},
  labelfont=footnotesize}
% IARIA requires figure caption to be
% below and centered 
\captionsetup[figure]{
  style=base,
  position=auto, % position option is NOT about forcing the label above/below, but ONLY about spacing!
  justification=centering,
  labelsep=period,
  font={footnotesize,rm}}
% For controlling the placement of the captions
% (table: top | figure: bottom), the package caption
% recommends to use package floatrow:
% (Without foatrom, the positioning is determined by
%  the textual (!) position of command \label in relation to
%  includegraphics/begin-tabular; a well-known latex aspect.)
\RequirePackage{floatrow}
\floatsetup[table]{capposition=top,captionskip=5pt}
\floatsetup[figure]{capposition=bottom,captionskip=8pt}

% IARIA subfigure captions require parentheses and footnotesize:
\ifnum\value{iaria@subfigtracker}=1
  \typeout{iaria class: load subfig package (use subfloat command).}
  \RequirePackage[caption=false,font=footnotesize]{subfig}
\fi
\ifnum\value{iaria@subcaptiontracker}=1
  \typeout{iaria class: load subcaption package (use subfigure command).}
  \RequirePackage{subcaption}
  % IARIA requires subfigure caption to number them with
  % parentheses around latin chars (like "(a)" and "(b)")
  \captionsetup[subfigure]{labelformat=parens,font=footnotesize}
\fi

% Balance/level columns at the last page / in bibliography
% DISCLAIMER: No solution is a 100%/perfect one!
% Mainstream option: pbalance (see https://ctan.org/pkg/pbalance)
% BUT: incompatible with arxiv automated process (!)
\ifnum\value{iaria@pbalancetracker}=1
  \typeout{iaria class: load pbalance package.}
  \RequirePackage{pbalance}
\fi
% Flushend => works with arxiv, but major incampatibility with lineno
% (and, thus, also with mindflow et al.)
\ifnum\value{iaria@flushendtracker}=1
  \typeout{iaria class: load flushend package.}
  \RequirePackage{flushend}
\fi

% ========================================================
% Double-blind submission support:
\newif\ifdoubleblind
\ifnum\value{iaria@doubleblindtracker}=1
  \doubleblindtrue
  \makeatletter
  % Replace author block with standardized anonymous placeholder
  \renewcommand{\author}[1]{%
    \gdef\@author{%
      \IEEEauthorblockN{Anonymous Authors}%
      \IEEEauthorblockA{\textit{Anonymous Affiliation}\\
      Anonymous Location\\
      Email: anonymous@example.com}%
    }%
  }
  % Suppress thanks footnotes and running headers
  \renewcommand{\thanks}[1]{}
  \renewcommand{\markboth}[2]{}
  % Strip PDF metadata
  \AtBeginDocument{%
    \hypersetup{%
      pdfauthor={Anonymous},%
      pdfsubject={},%
      pdfkeywords={}%
    }%
  }
  \makeatother
  % Convenience macro for conditional anonymization in document body
  \newcommand{\anonymize}[2][Omitted for double-blind review]{#1}
\else
  \doubleblindfalse
  \newcommand{\anonymize}[2][Omitted for double-blind review]{#2}
\fi
% ========================================================

% ========================================================
% Packages with recommendation to load them last:

% Allows to hyphenate a word that contains a dash:
% https://stackoverflow.com/questions/2193307
% /how-do-i-get-latex-to-hyphenate-a-word-that-contains-a-dash
% Use \-/ for a breakable dash that does not prevent the
% remainer of the word to be hyphenated.
\RequirePackage[shortcuts]{extdash}
% ========================================================

% Finally, we'll use \endinput to indicate that LaTeX can stop reading
% this file. LaTeX will ignore anything after this line.
\endinput
