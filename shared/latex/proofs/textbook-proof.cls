\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{textbook-proof}[2026/12/08 source-matched style prototype]
\LoadClass[UTF8,zihao=-4,openany,twoside]{ctexbook}
\RequirePackage{amsmath,unicode-math}
\RequirePackage{zhangyu}
\RequirePackage{needspace}
\NewDocumentCommand{\bookneedspace}{m}{\Needspace{#1}}
\RequirePackage{tikz}
\usetikzlibrary{arrows.meta,positioning,calc}
\RequirePackage[most]{tcolorbox}
\RequirePackage{enumitem}
\RequirePackage{geometry}
\RequirePackage{graphicx}
\RequirePackage[hypertexnames=false]{hyperref}
\hypersetup{bookmarksdepth=6}
% Outline entries are independent of the printed table of contents.
\newcounter{bookoutlineanchor}
\newcount\BookOutlineDepth
\newcount\BookOutlinePartOffset
\newcount\BookOutlineLastDepth
\BookOutlineDepth=0 \BookOutlinePartOffset=0
\newcommand{\BookOutlineEntry}[2]{%
  \global\BookOutlineLastDepth=\numexpr#1\relax
  \stepcounter{bookoutlineanchor}%
  \pdfbookmark[#1]{#2}{bookoutline.\arabic{bookoutlineanchor}}}
% Author only verified structural topics, never a whole ordinary enumerate.
% The positive relative depth is counted from the owning native heading,
% not from the most recent example or child. Does not touch .toc, old targets,
% example counters, or the running/native outline depth.
\NewDocumentCommand{\BookDetailBookmark}{O{1} m m}{%
  \begingroup
  \count@=\numexpr\BookOutlineDepth+#1\relax
  \ifnum#1<1\relax
    \ClassError{textbook-proof}{Bookmark detail '#2' is not beneath its owning heading}{%
      Supply a positive depth within the already displayed semantic hierarchy.}%
  \fi
  \ifnum\count@>\numexpr\BookOutlineLastDepth+1\relax
    \ClassError{textbook-proof}{Bookmark detail '#2' skips an intermediate heading}{%
      Mark a real parent before this subordinate title.}%
  \fi
  \ifnum\count@>6\relax
    \ClassError{textbook-proof}{Bookmark detail '#2' exceeds the supported outline depth}{%
      Remove the spurious level or add a verified, distinct shallower group.}%
  \fi
  \ifcsname bookdetail@#2\endcsname
    \ClassError{textbook-proof}{Duplicate semantic bookmark '#2'}{%
      Use a different stable key for a different real heading.}%
  \else
    \expandafter\gdef\csname bookdetail@#2\endcsname{}%
  \fi
  \global\BookOutlineLastDepth=\count@
  \ifhmode
    \pdfbookmark[\the\count@]{#3}{bookdetail-#2}%
  \else
    \Hy@raisedlink{\pdfbookmark[\the\count@]{#3}{bookdetail-#2}}%
  \fi
  \endgroup}
\newcommand{\BookOutlineHeading}[2]{%
  \global\BookOutlineDepth=\numexpr#1\relax
  \BookOutlineEntry{\number\BookOutlineDepth}{#2}}
\renewcommand{\BookOutlineExample}{%
  \BookOutlineEntry{\number\numexpr\BookOutlineDepth+1\relax}{例 \thebookexample}}
\pdfstringdefDisableCommands{%
  \def\hypertarget#1#2{#2}%
  \def\hyperlink#1#2{#2}%
  \def\displaystyle{}\def\ensuremath#1{#1}%
  \def\lim{lim}\def\to{→}\def\bullet{·}\def\infty{∞}%
}
\newlength{\BookPaperWidth}
\newlength{\BookPaperHeight}
\newlength{\BookInnerMargin}
\newlength{\BookOuterMargin}
\newlength{\BookTopMargin}
\newlength{\BookBottomMargin}
\setlength{\BookPaperWidth}{\paperwidth}
\setlength{\BookPaperHeight}{\paperheight}
\setlength{\BookInnerMargin}{17.5mm}
\setlength{\BookOuterMargin}{17.5mm}
\setlength{\BookTopMargin}{25mm}
\setlength{\BookBottomMargin}{19mm}
\ExplSyntaxOn
\keys_define:nn {textbook/page}
  {
    width .code:n = \dim_set:Nn \BookPaperWidth {#1},
    height .code:n = \dim_set:Nn \BookPaperHeight {#1},
    inner .code:n = \dim_set:Nn \BookInnerMargin {#1},
    outer .code:n = \dim_set:Nn \BookOuterMargin {#1},
    top .code:n = \dim_set:Nn \BookTopMargin {#1},
    bottom .code:n = \dim_set:Nn \BookBottomMargin {#1},
  }
\NewDocumentCommand{\BookSetupPage}{m}{%
  \keys_set:nn {textbook/page}{#1}%
  \geometry{paperwidth=\BookPaperWidth,paperheight=\BookPaperHeight,
    inner=\BookInnerMargin,outer=\BookOuterMargin,top=\BookTopMargin,
    bottom=\BookBottomMargin,headheight=13mm,headsep=8mm,footskip=11mm}}
\ExplSyntaxOff
\BookSetupPage{width=\paperwidth,height=\paperheight,inner=20mm,outer=20mm,top=25mm,bottom=20mm}
\setlength{\parindent}{\BookParagraphIndent}
\setlength{\parskip}{0pt}
% Keep natural inter-block spacing; short pages need not stretch to the foot.
\raggedbottom
\linespread{1}


\AtBeginDocument{%
  \fontsize{\BookBodyFontSize}{\BookBodyBaselineSkip}\selectfont
  \setlength{\parindent}{\BookParagraphIndent}}
\hypersetup{hidelinks}
\newcounter{bookpart}[chapter]
\newcounter{bookexample}[chapter]
\renewcommand{\thebookexample}{\thechapter.\arabic{bookexample}}
\renewcommand{\thesection}{\chinese{section}}
\renewcommand{\thesubsection}{\arabic{subsection}}

% Keep the public heading syntax close to ctexbook/LaTeX.  The chapter label
% is project data (for example, 讲 or 章), not part of the shared class.
\ExplSyntaxOn
\tl_new:N \g_textbook_chapter_label_tl
\tl_gset:Nn \g_textbook_chapter_label_tl {章}
\keys_define:nn {textbook/headings}
  { chapter_label .tl_gset:N = \g_textbook_chapter_label_tl }
\NewDocumentCommand{\BookSetupHeadings}{m}
  { \keys_set:nn {textbook/headings} {#1} }
\ExplSyntaxOff
\newlength{\BookContentsTitleShift}
\newlength{\BookContentsTitleXShift}
\newlength{\BookContentsListTop}
\newlength{\BookContentsRowGap}
\newlength{\BookContentsNumberWidth}
\setlength{\BookContentsTitleShift}{6.5mm}
\setlength{\BookContentsTitleXShift}{-5mm}
\setlength{\BookContentsListTop}{4mm}
\setlength{\BookContentsRowGap}{3.15mm}
\setlength{\BookContentsNumberWidth}{15mm}
\ExplSyntaxOn
\keys_define:nn {textbook/toc}
  {
    title_shift .code:n = \dim_set:Nn \BookContentsTitleShift {#1},
    title_xshift .code:n = \dim_set:Nn \BookContentsTitleXShift {#1},
    list_top .code:n = \dim_set:Nn \BookContentsListTop {#1},
    row_gap .code:n = \dim_set:Nn \BookContentsRowGap {#1},
    label_width .code:n = \dim_set:Nn \BookContentsNumberWidth {#1},
  }
\NewDocumentCommand{\BookSetupTOC}{m}
  { \keys_set:nn {textbook/toc} {#1} }
\cs_new:Npn \textbook_chapter_label: { \tl_use:N \g_textbook_chapter_label_tl }
\NewExpandableDocumentCommand{\BookChapterLabel}{}{\textbook_chapter_label:}
\ExplSyntaxOff

% Theme hooks: the base book class stays usable without a series-specific package.
\newcommand{\BookOpeningPageStyle}{plain}
\newcommand{\BookChapterNumberFont}{\bfseries}
\newcommand{\BookSetRunningMarks}[2]{}
\newcommand{\BookChapterHeading}[2]{\par\begin{center}\Large #1\par\medskip\LARGE #2\end{center}\par}
\NewDocumentCommand{\BookFrontHeading}{O{0mm}O{0mm}m}{%
  \par\vspace*{#1}\begin{center}\Huge #3\end{center}\vspace{#2}}
\newcommand{\textbook@chaptermark}[2]{%
  \BookSetRunningMarks{#1}{#2}}
\newcommand{\textbook@toclabel}[1]{{\xeCJKsetup{CJKecglue={}}\zhangyuHei\bfseries #1}}
\newif\iftextbook@frontmatter
\newif\iftextbook@appendix
\textbook@frontmatterfalse
\textbook@appendixfalse
\renewcommand{\appendix}{%
  \clearpage\setcounter{chapter}{0}%
  \renewcommand{\thechapter}{\Alph{chapter}}%
  \textbook@appendixtrue}
\newcommand{\textbook@chapterheading}[2]{%
  \clearpage
  \thispagestyle{\BookOpeningPageStyle}%
  \refstepcounter{chapter}%
  \setcounter{section}{0}\setcounter{subsection}{0}\setcounter{bookpart}{0}%
  \global\BookOutlineDepth=0 \global\BookOutlinePartOffset=0 \global\BookOutlineLastDepth=0
  \def\textbook@short{#1}%
  \ifx\textbook@short\@empty
    \def\textbook@short{#2}%
  \fi
  \phantomsection
  \iftextbook@appendix
    \addcontentsline{toc}{chapter}{\protect\numberline{\protect\textbook@toclabel{附录}}#1}%
    \BookChapterHeading{附录}{#2}%
    \textbook@chaptermark{附录}{#1}%
  \else
    \addcontentsline{toc}{chapter}{\protect\numberline{\protect\textbook@toclabel{第\arabic{chapter}\BookChapterLabel}}#1}%
    \BookChapterHeading{第\, {\BookChapterNumberFont\arabic{chapter}}\,\BookChapterLabel}{#2}%
    \textbook@chaptermark{第\arabic{chapter}\BookChapterLabel}{#1}%
  \fi}
\RenewDocumentCommand{\chapter}{s o m}{%
  \IfBooleanTF{#1}
    {\textbook@frontmattertrue\clearpage\thispagestyle{\BookOpeningPageStyle}%
     \setcounter{section}{0}\setcounter{subsection}{0}\setcounter{bookpart}{0}%
     \def\textbook@fronttitle{#3}\def\textbook@tocname{目录}%
     \ifx\textbook@fronttitle\textbook@tocname
       \thispagestyle{empty}\pdfbookmark[0]{#3}{contents}%
     \else\BookSetRunningMarks{}{#3}\fi
     \phantomsection
     \ifx\textbook@fronttitle\textbook@tocname
       \BookFrontHeading[\BookContentsTitleShift][\BookContentsTitleXShift]{#3}%
     \else
       \BookFrontHeading{#3}%
     \fi
     \def\textbook@prefacename{前言}%
     \ifx\textbook@fronttitle\textbook@prefacename\vspace{14mm}\fi}
    {\textbook@frontmatterfalse\IfValueTF{#2}
       {\textbook@chapterheading{#2}{#3}}
       {\textbook@chapterheading{#3}{#3}}}}
\newcommand{\textbook@tocchapter}[2]{%
  \addvspace{\BookContentsRowGap}%
  \@dottedtocline{0}{0pt}{\BookContentsNumberWidth}{#1}{#2}}
\renewcommand{\tableofcontents}{%
  \chapter*{目录}%
  \vspace*{\BookContentsListTop}%
  \begingroup\let\l@chapter\textbook@tocchapter\def\@tocrmarg{3em}\@starttoc{toc}\endgroup}

\newcommand{\textbook@sectionheading}[2]{%
  \par\addvspace{.9em}\refstepcounter{section}%
  \BookOutlineHeading{\numexpr1+\BookOutlinePartOffset\relax}{\chinese{section}、#1}%
  {\noindent\hspace*{\BookHeadingIndent}\BookSectionHeadingFont\fontsize{15.5bp}{22bp}\selectfont
   \color{\BookSectionTitleColor}%
   \chinese{section}、#2\par}%
  \nobreak\addvspace{.45em}}
\newcommand{\textbook@subsectionheading}[2]{%
  \par\addvspace{.65em}\refstepcounter{subsection}%
  \BookOutlineHeading{\numexpr2+\BookOutlinePartOffset\relax}{\arabic{subsection}. #1}%
  {\noindent\hspace*{\BookHeadingIndent}\zhangyuHei\fontsize{11.2bp}{17bp}\selectfont
   \arabic{subsection}.\,#2\par}%
  \nobreak\smallskip}
\RenewDocumentCommand{\section}{s o m}{%
  \IfBooleanTF{#1}
    {\par\addvspace{.85em}%
     {\noindent\hspace*{\BookHeadingIndent}\BookSectionHeadingFont\color{\BookSectionTitleColor}%
      \fontsize{15.5bp}{22bp}\selectfont #3\par}%
     \nobreak\addvspace{.5em}}
    {\IfValueTF{#2}{\textbook@sectionheading{#2}{#3}}{\textbook@sectionheading{#3}{#3}}}}
\RenewDocumentCommand{\subsection}{s o m}{%
  \IfBooleanTF{#1}
    {\par\addvspace{.65em}%
     {\noindent\hspace*{\BookHeadingIndent}\zhangyuHei\fontsize{11.2bp}{17bp}\selectfont #3\par}%
     \nobreak\smallskip}
    {\IfValueTF{#2}{\textbook@subsectionheading{#2}{#3}}{\textbook@subsectionheading{#3}{#3}}}}

% Research-object registry: body objects write stable metadata to .aux; the
% overview reads the previous run, while body headings link back to each row.
\ExplSyntaxOn
\seq_new:N \g_textbook_research_keys_seq
\prop_new:N \g_textbook_research_title_prop
\prop_new:N \g_textbook_research_parent_prop
\prop_new:N \g_textbook_research_code_prop
\prop_new:N \g_textbook_research_current_prop
\prop_new:N \g_textbook_research_child_count_prop
\tl_new:N \l_textbook_research_key_tl
\tl_new:N \l_textbook_research_parent_tl
\tl_new:N \l_textbook_research_title_tl
\tl_new:N \l_textbook_research_short_tl
\tl_new:N \l_textbook_research_code_tl
\tl_new:N \l_textbook_research_parent_code_tl
\tl_new:N \l_textbook_research_level_tl
\int_new:N \l_textbook_research_child_int
\keys_define:nn {textbook/researchobject}
  {
    parent .tl_set:N = \l_textbook_research_parent_tl,
    short_title .tl_set:N = \l_textbook_research_short_tl,
    level .choices:nn = {auto,section,subsection}
      { \tl_set_eq:NN \l_textbook_research_level_tl \l_keys_choice_tl }
  }
\msg_new:nnn {textbook-proof}{research-key}
  { Research-object~key~'#1'~must~start~with~a~letter~and~contain~only~ASCII~letters,~digits,~or~underscores. }
\msg_new:nnn {textbook-proof}{research-duplicate}
  { Research-object~key~'#1'~is~defined~more~than~once. }
\msg_new:nnn {textbook-proof}{research-parent}
  { Parent~research-object~'#1'~must~be~defined~before~its~children. }
\msg_new:nnn {textbook-proof}{research-empty}
  { No~research~objects~were~registered.~Compile~the~body~once~and~rerun. }
\cs_generate_variant:Nn \prop_if_in:NnTF {NVTF}
\cs_generate_variant:Nn \prop_get:NnNTF {NVNTF}
\cs_generate_variant:Nn \prop_gput:Nnn {NVn,NVx}
\cs_generate_variant:Nn \prop_item:Nn {NV}
\cs_new_protected:Npn \textbook_research_index_render:nnnn #1#2#3#4
  { \BookResearchIndexEntry{#1}{#2}{#3}{#4} }
\cs_generate_variant:Nn \textbook_research_index_render:nnnn {VVnV}
\cs_new_protected:Npn \textbook_research_record:nnnn #1#2#3#4
  {
    \prop_if_in:NnF \g_textbook_research_title_prop {#1}
      { \seq_gput_right:Nn \g_textbook_research_keys_seq {#1} }
    \prop_gput:Nnn \g_textbook_research_title_prop {#1} {#3}
    \prop_gput:Nnn \g_textbook_research_parent_prop {#1} {#2}
    \prop_gput:Nnn \g_textbook_research_code_prop {#1} {#4}
  }
\cs_generate_variant:Nn \textbook_research_record:nnnn {VVVV}
\NewDocumentCommand{\textbookresearchrecord}{m m m m}
  { \textbook_research_record:nnnn {#1}{#2}{#3}{#4} }
\cs_new_protected:Npn \textbook_research_begin:nnn #1#2#3
  {
    \tl_set:Nn \l_textbook_research_key_tl {#2}
    \tl_set:Nn \l_textbook_research_title_tl {#3}
    \tl_set:Nn \l_textbook_research_short_tl {#3}
    \tl_clear:N \l_textbook_research_parent_tl
    \tl_set:Nn \l_textbook_research_level_tl {auto}
    \keys_set:nn {textbook/researchobject} {#1}
    \regex_match:nnTF {\A[A-Za-z][A-Za-z0-9_]*\Z} {#2}
      { \textbook_research_register: }
      { \msg_error:nnn {textbook-proof}{research-key}{#2} }
    \hypertarget{researchobject_body_#2}{}
    \str_if_eq:VnTF \l_textbook_research_level_tl {subsection}
      { \textbook_research_subsection_heading:nnnn {#2}{\tl_use:N \l_textbook_research_code_tl}{\tl_use:N \l_textbook_research_short_tl}{#3} }
      {
        \str_if_eq:VnTF \l_textbook_research_level_tl {section}
          { \textbook_research_section_heading:nnnn {#2}{\tl_use:N \l_textbook_research_code_tl}{\tl_use:N \l_textbook_research_short_tl}{#3} }
          {
            \tl_if_blank:VTF \l_textbook_research_parent_tl
              { \textbook_research_section_heading:nnnn {#2}{\tl_use:N \l_textbook_research_code_tl}{\tl_use:N \l_textbook_research_short_tl}{#3} }
              { \textbook_research_subsection_heading:nnnn {#2}{\tl_use:N \l_textbook_research_code_tl}{\tl_use:N \l_textbook_research_short_tl}{#3} }
          }
      }
    \label{researchobject_page_#2}
    \ignorespaces
  }
\cs_new_protected:Npn \textbook_research_register:
  {
    \prop_if_in:NVTF \g_textbook_research_current_prop \l_textbook_research_key_tl
      { \msg_error:nnV {textbook-proof}{research-duplicate}\l_textbook_research_key_tl }
      {
        \prop_gput:NVn \g_textbook_research_current_prop \l_textbook_research_key_tl {1}
        \tl_clear:N \l_textbook_research_code_tl
        \tl_if_blank:VTF \l_textbook_research_parent_tl
          {
            \tl_set:Nn \l_textbook_research_code_tl {O}
            \tl_if_eq:NnT \l_textbook_research_level_tl {auto}
              { \tl_set:Nn \l_textbook_research_level_tl {section} }
          }
          {
            \prop_get:NVNTF \g_textbook_research_code_prop \l_textbook_research_parent_tl \l_textbook_research_parent_code_tl
              {
                \prop_get:NVNTF \g_textbook_research_child_count_prop \l_textbook_research_parent_tl \l_tmpa_tl
                  { \int_set:Nn \l_textbook_research_child_int {\l_tmpa_tl + 1} }
                  { \int_set:Nn \l_textbook_research_child_int {1} }
                \prop_gput:NVx \g_textbook_research_child_count_prop \l_textbook_research_parent_tl
                  {\int_use:N \l_textbook_research_child_int}
                \tl_set:Nx \l_textbook_research_code_tl
                  {\exp_not:V \l_textbook_research_parent_code_tl .\int_use:N \l_textbook_research_child_int}
                \tl_if_eq:NnT \l_textbook_research_level_tl {auto}
                  { \tl_set:Nn \l_textbook_research_level_tl {subsection} }
              }
              {
                \msg_error:nnV {textbook-proof}{research-parent}\l_textbook_research_parent_tl
                \tl_set:Nn \l_textbook_research_code_tl {O}
              }
          }
        \textbook_research_record:VVVV
          \l_textbook_research_key_tl
          \l_textbook_research_parent_tl
          \l_textbook_research_title_tl
          \l_textbook_research_code_tl
        \if@filesw
          \iow_now:Nx \@auxout
            {\token_to_str:N \textbookresearchrecord
             {\exp_not:V \l_textbook_research_key_tl}
             {\exp_not:V \l_textbook_research_parent_tl}
             {\exp_not:V \l_textbook_research_title_tl}
             {\exp_not:V \l_textbook_research_code_tl}}
        \fi
      }
  }
\cs_new_protected:Npn \textbook_research_section_heading:nnnn #1#2#3#4
  { \section[#3]{#4\BookResearchBacklink{#1}{#2}} }
\cs_new_protected:Npn \textbook_research_subsection_heading:nnnn #1#2#3#4
  { \subsection[#3]{#4\BookResearchBacklink{#1}{#2}} }
\cs_new_protected:Npn \textbook_research_index_one:n #1
  {
    \prop_get:NnN \g_textbook_research_code_prop {#1} \l_textbook_research_code_tl
    \prop_get:NnN \g_textbook_research_title_prop {#1} \l_textbook_research_title_tl
    \prop_get:NnN \g_textbook_research_parent_prop {#1} \l_textbook_research_parent_tl
    \textbook_research_index_render:VVnV
      \l_textbook_research_code_tl
      \l_textbook_research_title_tl
      {#1}
      \l_textbook_research_parent_tl
  }
\NewDocumentCommand{\printresearchobjects}{}
  {
    \par\addvspace{.6em}
    \seq_if_empty:NTF \g_textbook_research_keys_seq
      {\msg_warning:nn {textbook-proof}{research-empty}}
      {\seq_map_inline:Nn \g_textbook_research_keys_seq {\textbook_research_index_one:n {##1}}}
    \par
  }
\NewDocumentEnvironment{researchobject}{O{} m m}
  {\group_begin:\textbook_research_begin:nnn {#1}{#2}{#3}}
  {\par\group_end:}
\ExplSyntaxOff
\NewDocumentCommand{\researchobjectref}{m m}
  {\hyperlink{researchobject_body_#1}{#2}}

% Map generation needs a separate display annotation; it must not overload
% LaTeX's standard optional short-title argument.
\NewDocumentCommand{\BookMapSection}{o O{} O{} m m}{%
  \par\addvspace{.9em}\refstepcounter{section}%
  \IfNoValueTF{#1}{\BookOutlineHeading{\numexpr1+\BookOutlinePartOffset\relax}{\chinese{section}、#4}}%
    {\BookOutlineHeading{\numexpr1+\BookOutlinePartOffset\relax}{\chinese{section}、#1}}%
  {\noindent\hspace*{\BookHeadingIndent}\BookSectionHeadingFont\fontsize{15.5bp}{22bp}\selectfont
   #3\booknavigationlink{#2}{\textcolor{\BookSectionTitleColor}{\chinese{section}、#4}}%
   \if\relax\detokenize{#5}\relax\else\space\bookheadingtag{#5}\fi\par}%
  \nobreak\addvspace{.45em}}
\NewDocumentCommand{\BookMapSubsection}{o O{} O{} m m}{%
  \par\addvspace{.65em}\refstepcounter{subsection}%
  \IfNoValueTF{#1}{\BookOutlineHeading{\numexpr2+\BookOutlinePartOffset\relax}{\arabic{subsection}. #4}}%
    {\BookOutlineHeading{\numexpr2+\BookOutlinePartOffset\relax}{\arabic{subsection}. #1}}%
  {\noindent\hspace*{\BookHeadingIndent}\zhangyuHei\fontsize{11.2bp}{17bp}\selectfont
   #3\booknavigationlink{#2}{\arabic{subsection}.\,#4}%
   \if\relax\detokenize{#5}\relax\else\space\textcolor{bookblue}{\zhangyuHei #5}\fi\par}%
  \nobreak\smallskip}
\newcommand{\bookannotation}[1]{\textcolor{bookblue}{\zhangyuHand\small #1}}
\newcommand{\booktag}[1]{\textcolor{bookblue}{\bfseries(#1)}}
% Backward-compatible aliases for existing source files. New content should
% use the standard \chapter / \section / \subsection interface above.
\newcommand{\lecture}[1]{\chapter{#1}}
\newcommand{\frontchapter}[1]{%
  \chapter*{#1}%
  \def\textbook@fronttitle{#1}\def\textbook@tocname{目录}%
  \ifx\textbook@fronttitle\textbook@tocname\else
    \addcontentsline{toc}{chapter}{#1}%
  \fi}
\newcommand{\frontsection}[1]{\bookfrontsection{#1}}
\newcommand{\booksection}[2]{\BookMapSection{#1}{#2}}
\newcommand{\booksubsection}[2]{\BookMapSubsection{#1}{#2}}
% The map target wraps the visible title, while outline text and body
% destination creation remain outside the link.
\newcommand{\bookmappedsection}[4]{%
  \BookMapSection[#3][#2][\booknavigationanchor{#1}]{%
    #3\if\relax\detokenize{#4}\relax\else\space\bookheadingtag{#4}\fi}{}}
\newcommand{\bookmappedsubsection}[3]{%
  \BookMapSubsection[#3][#2][\booknavigationanchor{#1}]{#3}{}}
\newcommand{\bookfrontsection}[1]{%
  \par\addvspace{.85em}\refstepcounter{section}%
  {\noindent\hspace*{\BookHeadingIndent}\BookSectionHeadingFont\color{\BookSectionTitleColor}%
   \fontsize{15.5bp}{22bp}\selectfont\chinese{section}、#1\par}%
  \nobreak\addvspace{.5em}}
\newcommand{\bookmaketoc}{\tableofcontents}
\newcommand{\bookprintpage}{\clearpage\thispagestyle{textbook}\setcounter{page}{2}}




