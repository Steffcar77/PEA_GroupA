# Diario del percorso – PEA Group A, progetto 4

Spostato da CLAUDE.md il 24 novembre 2026, senza modifiche al testo delle voci precedenti.
Contiene: il diario dei passi, le note sui risultati, i passi completati (a0)–(e) e la verifica
di completezza del 23 novembre 2026. Regole, decisioni, Registro deviazioni, Stato e Prossimi
passi restano in CLAUDE.md.

## Diario
22 novembre 2026 – Primo compito (Stefano)
- Cosa: lettura di CLAUDE.md, booklet (card 4 e standard comune) e script del prof; controllo
  ambiente; creati run_all_g4.R e g4/07_sample_checks.R; README aggiornato.
- Perché: avere un'esecuzione riproducibile del kit senza toccare template/, con controlli
  automatici, e documentare il campione (punto 2 dello standard).
- Risultato: R 4.5.3, sfa 1.2.0, FEAR 5.0. Controlli superati: teaching_panel rigenerato
  identico per contenuto; 244 / 183 / 180 righe; 60 università (esclusa Siena Stranieri).
  ADJUNCT 2023 tutto 0 (61/61), nessuno zero nel 2020–2022. OLS di 06: 0.011 (SE 0.350).
- Problemi: 01 sovrascrive teaching_panel nella cartella in cui gira → il kit gira in
  output/template_run/ e il master cancella il CSV copiato prima di 01. SFA NHN con Hessiana
  singolare: l'ipotesi iniziale (sigma_u → 0) è stata smentita dagli output (sigma_u = 0.359).

22 novembre 2026 – a0: lettura degli output già prodotti
- Cosa: coefficiente NHN_Z, simulazione randomizzata, scatter di 06.
- Perché: capire cosa dicono gli output del prof prima di aggiungere analisi.
- Risultato: NHN_Z +0.416 nell'equazione di sigma_u (tra atenei, SE ottimisti); la simulazione
  ritrova i valori veri (A: 0.108 / 0.118 vs 0.12; B: 0.110 vs 0.118, scala −0.353 vs −0.4);
  scatter senza relazione lineare chiara, variazione quasi tutta tra atenei.
- Problemi: nessuno.

22 novembre 2026 – g4/08, 09, 10 (Blocco 1)
- Cosa: 08 SD di log(S/F) tra e dentro gli atenei + figura; 09 scomposizione
  Δlog(S/F) = Δlog S − Δlog F (grezza, al netto degli effetti anno, livelli al netto di
  effetti ateneo e anno) + conteggio dei segni + figura; 10 sei colonne OLS.
- Perché: punto 5 dello standard (variazione che identifica l'effetto) e richieste della card
  (scomposizione del rapporto, risultati con e senza effetti fissi di università).
- Risultato:
  - 08: SD totale 0.229, tra atenei 0.223 (93.8% della somma dei quadrati), dentro 0.057 (6.2%),
    al netto di effetti ateneo e anno 0.037 (2.6%). Coincidono con l'esposizione di 06.
    Il rapporto medio scende ogni anno (S/F mediano 29.4 → 29.1 → 27.5).
  - 09: quota studenti 0.46 (2020–21), 0.49 (2021–22), 0.42 (insieme), 0.48 al netto degli
    effetti anno, 0.58 nei livelli al netto di effetti ateneo e anno. Nessuna quota fuori [0, 1].
    Segni su 120 variazioni: studenti giù e docenti su 56, entrambi su 44, entrambi giù 13,
    studenti su e docenti giù 4, docenti invariati 3. Il rapporto sale solo 17 volte su 120:
    nel periodo il rapporto cala soprattutto perché crescono i docenti.
  - 10: log(S/F) = −0.366 (0.479) e −0.493 (0.468) con soli effetti anno; 0.167 (0.090) e
    0.142 (0.087) con quote 2018; 0.005 (0.345) e 0.011 (0.350) con effetti fissi di ateneo.
    La colonna (6) riproduce 06 (tolleranza 1e-8). Con effetti fissi l'IC95 è circa [−0.69, 0.71].
- Problemi: in 08 la quota di varianza della riga "Total" usciva 19.11 (errore di formula),
  corretto; in fig_09 un'etichetta copriva un punto, spostata.
- Correzioni successive: in 08 le quote di varianza usano le somme dei quadrati
  (SS tra 93.8% + SS dentro 6.2% = 100%; al netto di effetti ateneo e anno 2.6%, parte del dentro);
  le SD restano con n−1. In 10 aggiunto l'R² within per le colonne (5)–(6).
- Idea da discutere (NON è una decisione): nel 2020–22 i docenti crescono anche per i piani
  straordinari di assunzione (variabile EXTRAORDINARY FUNDING PLANS). Potrebbe essere un
  intervento di tipo "teaching relief" da proporre nella richiesta di dati, con un limite:
  i criteri di riparto dei piani includono la VQR, quindi l'assegnazione non è indipendente
  dalla ricerca.

22 novembre 2026 – g4/11: sensibilità della NHN di 06 ai valori iniziali (punto b)
- Cosa: NHN di 06 (carico nella frontiera) da 32 partenze (20 griglia λ×σ da OLS, 10 perturbazioni
  ±10% della soluzione di 06 con set.seed(20261122), 1 dalla NHN_Z, 1 dalla soluzione di 06);
  profilo della logLik su λ fisso (1 → 1e5) con una logLik NHN nostra, verificata contro sfa;
  errori clusterizzati per ateneo (vcovCL HC1, df 59) per la NHN migliore e per la NHN_Z.
  Interruttore RUN_SENSITIVITY in run_all_g4.R (TRUE di default, obbligatorio per la consegna).
- Perché: punto 4 dello standard (sensibilità ai valori iniziali, confini della varianza).
- Risultato:
  - la logLik sale sempre verso σ_v → 0: profilo 37.56 (λ = 1) → 41.29 (λ = 9.37) → 47.48
    (λ = 1000) → 47.85 (λ = 1e5). Nessun massimo interno affidabile trovato nelle prove:
    l'ipotesi dei "due massimi locali" NON è confermata; il profilo esplorato tende al
    confine σ_v = 0 (frontiera deterministica), senza provare un risultato globale;
  - 23 partenze su 32 finiscono al confine (λ > 100 o σ_v < 0.001; logLik 45.9–47.85, quasi tutte
    con codice 52 di L-BFGS-B, σ_v fino a 1e-8), anche quella che parte esattamente dalla soluzione
    di 06; le altre 9 si fermano a logLik 40.9–43.7, sotto il profilo esplorato;
  - coefficiente del carico nella frontiera: da −0.04 a −0.15 nelle soluzioni interne,
    da −0.162 a −0.167 al confine: dipende dal punto in cui si ferma l'ottimizzatore;
  - errori clusterizzati della NHN migliore: non calcolabili (Hessiana non invertibile);
  - NHN_Z rifatta dai coefficienti di 06: logLik 44.856 (06: 44.742), carico in log σ_u = 0.491,
    SE del modello 0.175, SE clusterizzato 0.537, t = 0.91, p = 0.36.
- La soluzione al confine NON va adottata come risultato: è una diagnostica. La NHN con il carico
  nella frontiera non è identificata bene in questo campione.
- Con gli errori clusterizzati la NHN_Z perde la significatività (SE da 0.173 a 0.537).
  OLS e SFA insieme non mostrano un'associazione robusta, coerentemente con il 2.6% di
  variazione dentro gli atenei.
- La NHN_Z rifatta con keep_objective dà 0.491 invece di 0.416: anche il fit di 06 era fermo prima
  del massimo. Nel report si riporta 06 com'è e la nostra stima come sensibilità.
- Da verificare nel Blocco 2: se la deriva della NHN verso σ_v → 0 dipende dagli atenei molto piccoli.
- Problemi: il profilo con il solo BFGS a partenza calda si bloccava (logLik sotto i fit di sfm);
  risolto con tre partenze per ogni λ e rifinitura con nlminb. Etichetta della figura spostata.

23 novembre 2026 – g4/12: frontiera "solo ricerca" con FEAR (Blocco 2, tronco comune)
- Cosa: deflatore NIC da data/C16.pdf (Tavola 16.10: 2020 = 102.7, 2021 = 104.7, 2022 = 113.2,
  verificati anche con le variazioni −0.2, +1.9, +8.1); frontiera pooled 2021–2023, 61 atenei,
  183 righe (anche Siena Stranieri, esclusa in 06); ap (NDEL 12), test .fast, DEA/FDH con
  intervalli per subsampling, figura efficienza contro carico. 12 è sempre nel master (circa 3 min).
- Perché: punti 7–11 del piano; punto 4 dello standard (benchmark con diagnostiche).
- Prove dei tempi (costi nominali, solo prova): dea.subsample 44 s; ap NDEL 12 11 s;
  test.convexity bootstrap con NSPLIT 10 e NREP 200 46 s; test.convexity.fast NSPLIT 1000 24 s;
  test.rts.fast NSPLIT 1000 85 s. La prima prova si era bloccata sui test bootstrap con NREP 1000.
  Scelta: versioni .fast con NSPLIT = 1000, perché il FEAR-chapter dice che servono almeno 1000
  divisioni del campione per togliere l'ambiguità dovuta alla divisione casuale.
- Errore di lettura corretto: le versioni .fast NON danno p-value ma indicatori rifiuto (1) /
  non rifiuto (0) ai livelli 10%, 5%, 1% (disuguaglianza di Markov; codice della funzione e
  FEAR-chapter). Avevo letto "0 0 0" come p = 0 (convessità respinta): è il contrario.
  Con NSPLIT = 10 (bootstrap) la convessità non era respinta (p = 0.875 e 0.105, costi nominali)
  e con NSPLIT = 1000 (.fast) nemmeno: i due risultati concordano. Nelle tabelle si riporta
  "rejected / not rejected" ai tre livelli.
- Dimensione dei sottocampioni: subsample.sizes = NULL, cioè FEAR sceglie m per ogni osservazione
  con il metodo di Simar e Wilson (2011a), come raccomanda il FEAR-chapter (un m non ottimizzato
  dà intervalli con copertura scarsa). Candidati m = 2–37 (36 valori); m scelto al 95%:
  mediana 25, da 2 a 35.
- Risultato (costi deflazionati):
  - test: convessità non respinta a 10/5/1%; CRS non respinto a 10/5/1% → regola fissata:
    DEA con rendimenti costanti (RTS = 3). Non respingere non prova che l'ipotesi sia vera;
  - efficienti (punteggio 1): 3 su 183 (1.6%): Catanzaro 2021, Molise 2021, Bari Politecnico 2022;
    per anno 2 / 1 / 0;
  - Farrell output mediano 1.254 (2021), 1.310 (2022), 1.404 (2023); medio 1.87 / 2.01 / 2.18
    (medie tirate dai piccoli atenei umanistici: Napoli L'Orientale fino a 27, Siena Stranieri
    12–15, Perugia Stranieri circa 5). Ampiezza mediana dell'IC95: 0.07;
  - il peggioramento 2021 → 2023 è coerente con il possibile problema di indicizzazione Scopus
    (da controllare con la frontiera per anno in 13);
  - ap segnala 13 atenei-anno, quasi tutti grandi (Verona è di media dimensione: 838 docenti;
    correzione del 28 novembre 2026): Roma La Sapienza (3 anni), Napoli Federico II (3),
    Bologna 2022–23, Milano 2021 e 2023, Padova 2023, Torino 2023, Verona 2023. Nessuno è tra i
    piccoli dello scatter; i loro residui NHN di 06 sono nella media (percentili 0.22–0.91).
    Quindi ap non spiega la deriva della NHN con i piccoli atenei: quel punto resta aperto;
  - figura: relazione a campana (lowess, solo descrittiva), come lo scatter grezzo di 06;
    efficienza più alta a carichi intermedi (log S/F circa 3.2–3.6), più bassa agli estremi,
    dove stanno pochi atenei, spesso piccoli e specializzati. È un confronto tra atenei, non un
    effetto del carico.
- Problemi: residuals() di sfa non funziona su un fit salvato → residuo NHN calcolato come
  y − x'b sul campione di 06. Nella figura le etichette degli outlier si sovrapponevano:
  sostituite da una croce (nomi in table_12_outliers.csv).

23 novembre 2026 – g4/13: robustezze della frontiera (punto d) e nota per la prof (punto e)
- Cosa: 7 versioni, ognuna con la regola dello stimatore di 12 (test .fast, NSPLIT 1000):
  R1–R3 frontiera per anno; R4 costi nominali; R5 docenti + assegnisti; R6 senza gli outlier di ap;
  R7 senza Napoli L'Orientale, Siena Stranieri, Perugia Stranieri. Per ognuna: stimatore, Farrell
  mediano, quota di efficienti, Spearman con 12. Figura riassuntiva a punti (anche per le slide).
  Sotto RUN_SENSITIVITY solo il test.convexity bootstrap (deviazione n. 7).
- Perché: robustezze previste nelle decisioni confermate; sensibilità al riferimento annuale
  e alla possibile copertura degli atenei umanistici. Questi confronti non verificano da soli
  un ritardo di indicizzazione o un errore di misura (precisazione della revisione del 23 novembre).
- Risultato:
  - R1–R6: sempre DEA CRS; Farrell mediano 1.18–1.33; Spearman 0.91–1.00. Con la frontiera
    per anno il peggioramento del 2023 si attenua (mediane 1.18, 1.29, 1.28 contro 1.25, 1.31,
    1.40 della frontiera pooled). Gli assegnisti (R5) spostano un po' la classifica (0.906);
  - R6: si tolgono 13 osservazioni ateneo-anno di 7 atenei; Roma La Sapienza e Napoli
    Federico II sono segnalati in tutti e 3 gli anni, quindi escono del tutto (59 atenei);
  - R7: senza i 3 atenei umanistici la convessità è RESPINTA → FDH, 72 efficienti su 174 (41%),
    Farrell mediano 1.03, Spearman 0.805. Quei 3 atenei condizionano la scelta dello stimatore:
    va scritto nel report.
  - test.convexity bootstrap (NSPLIT 10, NREP 200, dati principali): p = 0.625 (statistica media)
    e 0.685 (Kolmogorov-Smirnov): convessità non respinta, coerente con il test .fast.
- Problemi: il test.rts bootstrap (NSPLIT 10, NREP 200) girava ancora dopo circa 30 minuti →
  tolto (deviazione n. 7). In R6 la nota iniziale "non atenei interi" era imprecisa → resa
  automatica ed esatta.
- Nota per la prof: report/note_for_professor.md (struttura approvata, 7 punti, con il limite di
  misura di Scopus e quattro domande nella versione aggiornata: idea B, scelta di Z,
  formato/durata e trattamento dei tre atenei umanistici).

23 novembre 2026 – colonna (7) in 10 e correzione del piano per l'idea B
- Cosa: in 10 aggiunta la colonna (7) = colonna (6) con log(studenti regolari / docenti) in t−1
  ("NUMBER OF REGULAR STUDENTS" dall'Excel, foglio Dataset 20-23). Il controllo di riproduzione
  di 06 resta sulla colonna (6) e passa. Nel piano: cdea/cfdh → efficienza condizionata via
  XREF/YREF (vedi idea B).
- Risultato: colonna (7) = 0.118 (SE 0.270; IC95 −0.42, 0.66), contro 0.011 (0.350) della (6);
  R² within 0.087. Stessa conclusione: stima imprecisa, nessuna associazione robusta.
- Note: verificato nell'help di FEAR che ESTIMATOR vale 1 = FDH, 2 = DEA VRS, 3 = DEA CRS
  (test.means, test.sep.cont.fast). Il pacchetto np 0.80.2 è stato installato sul PC di Stefano
  ma NON è usato dal progetto (14 senza cross-validation): non è una dipendenza.
  14 non creato: si aspetta la conferma della prof sull'idea B.

23 novembre 2026 – g4/15: figure e tabelle per report e presentazione (Codex)
- Cosa: dopo l'ok di Stefano a procedere, creato g4/15_final_figures_tables.R e aggiunto al
  master dopo 13. Sei tabelle CSV e un indice HTML leggibile in output/tables/; quattro
  figure 16:9, ciascuna in PNG e PDF vettoriale, in output/figures/ (prefisso fig_15_).
- Perché: rendere presentabili gli output già disponibili, senza nuove stime né pacchetti.
- Contenuto: campione e descrittive di 07, confronto campioni di 12, tutte le sette colonne
  OLS di 10, robustezze di 13; figure sulla variazione di 08, efficienza-carico di 12,
  robustezze di 13 e matrice efficienza-volume. Ogni punto della matrice è un ateneo:
  mediana di 1/Farrell e mediana delle pubblicazioni sui tre anni; soglie alle mediane
  dei 61 atenei, asse pubblicazioni logaritmico, etichette su pochi estremi deterministici.
- Interpretazione: confronti descrittivi; nessuna misura di qualità complessiva o effetto
  causale. Indicati il passaggio DEA/FDH in R7 e i limiti degli intervalli della frontiera
  pooled. I punteggi di frontiere diverse non sono direttamente confrontabili in livello.
- Verifica: master completo con RUN_SENSITIVITY = TRUE concluso da Rscript --vanilla,
  exit code 0 e tutti i controlli superati; risultati delle robustezze confermati.
  Resta l'avviso previsto per NREP = 200 nel test bootstrap (deviazione 7).
  Primo controllo visivo: spostata la legenda dello scatter, aumentato il margine
  sinistro della matrice a quadranti e rese esplicite le tacche dell'asse delle robustezze.
  Rigenerazione grafica tramite il master in modalita --presentation-only (deviazione 8).
  Esito finale: rigenerazione riuscita (exit code 0), quattro figure controllate a vista,
  PNG 2400 x 1350 (16:9) e collegamenti locali dell'indice HTML verificati.
- Problema di ambiente: il primo avvio ereditava LANG/LC_ALL/LC_CTYPE = C.UTF-8,
  non accettato da R su Windows; il confronto dei panel si fermava su quattro nomi.
  Riavviato il master eliminando queste variabili solo dalla shell di esecuzione:
  il controllo dei panel passa, senza modificare dati o controlli. Nota aggiunta al README.
- Prossimi passi di quella sessione: DAG e report; 14 solo dopo conferma della prof.
  Aggiornamento successivo: DAG completato in 16, report rinviato da Stefano.

23 novembre 2026 – g4/16 e revisione complessiva (Codex)
- Richiesta: creare il DAG, rinviare il report e chiarire se il lavoro è finito.
- Creato 16 in base R, senza pacchetti nuovi: otto nodi, dodici frecce, controllo di
  aciclicità, PNG/PDF 16:9 e tre CSV con nodi, frecce e limiti. Inserito nel master e
  nell'indice HTML di 15; --presentation-only include ora anche 16.
- Riletti booklet (pp. 1, 5 e 12), metadata Excel, note, script e tabelle; consultata
  la policy ufficiale Elsevier sulla copertura Scopus. Correzioni nella deviazione 9.
- Corretti anche commenti di 09/10: la variazione al netto dei soli effetti fissi precede
  gli altri controlli, e totale/risorse fisse sono target ipotetici. Nessun calcolo cambiato.
- Non creati report_draft.md né theory_QA.md. Nessuna nuova stima o estensione A/B.
- Verifica: modalità presentazione riuscita, DAG controllato a vista; master completo
  con RUN_SENSITIVITY = TRUE concluso da Rscript --vanilla, exit code 0. Otto controlli
  precedenti superati, 15 e 16 rigenerati, robustezze numericamente confermate. Resta
  l'avviso già documentato per NREP = 200. Verificati collegamenti HTML, formato 16:9,
  otto nodi/dodici frecce, identità degli script del kit con le copie eseguite e assenza di .RData.

24 novembre 2026 – Verifica dopo il lavoro di Codex e riordino della documentazione (Stefano)
- Cosa: verifica in sola lettura. MD5 dei 21 file di template/ e docs/: tutti identici agli
  originali. Riletti 15 e 16: usano solo output esistenti, percorsi relativi, figure in scala
  di grigi distinte da simboli e linee, numeri coerenti con 08, 10 e 13; DAG con 8 nodi e
  12 frecce come in CLAUDE.md. Nessun .RData, nessun percorso assoluto in g4/ e nel master,
  README coerente con g4_scripts, Registro deviazioni 1–9 completo.
- Esecuzione: master da sessione pulita (Rscript --vanilla, senza LANG/LC_ALL/LC_CTYPE), con
  RUN_SENSITIVITY = FALSE impostato solo in memoria da un wrapper fuori dal progetto
  (run_all_g4.R non modificato). Exit code 0, tutti gli 8 controlli superati, circa 518 s.
  Tabelle di 13 rigenerate identiche byte per byte alle precedenti.
- Correzioni approvate da Stefano:
  - nota alla prof: copertura probabilmente limitata delle monografie umanistiche in italiano
    (da verificare); attenuazione del 2023 con frontiere annuali coerente con uno shift comune,
    non dimostrato; "barely changes" sostituito da "less than their standard errors"
    (colonne 1→2: da −0.37 a −0.49, SE circa 0.47);
  - README: .claude/ esclusa dalla consegna; aggiunto questo file;
  - diario, note sui risultati e verifica di completezza spostati da CLAUDE.md a questo file;
    CLAUDE.md abbreviato.
- Problemi: output/sessionInfo.txt riflette ora un'esecuzione con RUN_SENSITIVITY = FALSE.
  Prima della consegna serve l'esecuzione completa con RUN_SENSITIVITY = TRUE.

28 novembre 2026 – Correzioni dell'audit del 27 novembre (Stefano)
- Cosa: correzioni proposte in report/audit_2026-11-27.md, approvate da Stefano (deviazioni 10–13).
  - 07: copia del gruppo del project panel con adjunct 2023 = NA
    (output/g4_project_panel_2020_2023.csv; cambiano solo 61 celle); il flusso del campione
    la usa. Nuova table_07_data_notes.csv: adjunct 2023; Perugia Stranieri docenti 55 → 69
    (+25.5%, la variazione annua più grande del panel); Molise con la quota di gestione
    corrente più bassa nel 2020 (17.9%), componenti dei costi coerenti, salto 2022 +38.1%.
  - 09: "più studenti a docenti fermi" = dlog S > 0 e |dlog F| ≤ 0.01: 4 casi su 120
    (esatti 1, entro ±2% 9). Nell'audit i "4 casi" erano studenti su e docenti giù:
    non coincidono con questa definizione (correzione della nota del 27/11).
  - 11: NHN_Z con ri-stima (0.491, logLik 44.856, SE cluster 0.537, cite = TRUE) e soluzione
    del kit (0.416, logLik 44.742, SE cluster 0.538 solo per confronto: scores fino a |1.56|);
    likelihood piatta nella direzione del carico. Elasticità NHN_Z 0.717 (0.094) e 0.302
    (0.072), somma 1.020 (0.026). Le elasticità 0.70 / 0.32 della NHN non identificata non si
    citano (regola in CLAUDE.md). Note di identificazione: asimmetria OLS +0.150, profilo
    monotono, 23 partenze su 32 al confine, matrice d'informazione numericamente singolare.
  - 12: gap_to_next = ratio[2,i] − ratio[1,i]; stacchi maggiori a 1 (0.026) e 4 (0.024)
    eliminazioni. 45 intervalli su 183 con m < 10 (16 / 12 / 17 per anno, 29 atenei; in tutti e
    tre gli anni Camerino, Cassino, Catanzaro, Sannio, Urbino): non concentrati in un anno.
    Nota sul perché l'intervallo sta sopra la stima. Colonna estimator_short letta da 13 e 15.
  - 13: bootstrap della convessità con NREP 1000: p = 0.641 e 0.648 (prima 0.625 e 0.685 con
    NREP 200); nessun avviso FEAR. La regola dello stimatore resta sui test .fast.
  - 15: legenda dello scatter in alto, titolo e sottotitolo dei quadranti staccati, piè di
    pagina sugli intervalli; "the main frontier", "The frontier sample".
  - Documentazione: CLAUDE.md, README, nota alla prof (updated 28 November 2026).
- Perché: dubbi e problemi dell'audit (punti 5, 7, 9, 12, 13, 16, 17, 21, 22 e robustezza del codice).
- Verifica: esecuzione completa da sessione pulita (Rscript --vanilla, senza LANG/LC_ALL/LC_CTYPE,
  RUN_SENSITIVITY = TRUE), exit code 0, 8 controlli superati. Confronto con gli output
  precedenti: campione, coefficiente di 06, colonne OLS, test .fast, punteggi, intervalli,
  mediane e robustezze identici; cambiano solo le tabelle e colonne nuove, le note, i p-value
  del bootstrap e le figure di 12 e 15. Fit SFA di 06 identici (cambia solo il tempo di calcolo).
- Problemi: nessuno. Variabile phd non toccata (passo separato).

28 novembre 2026 – Dottorandi nell'input lavoro della frontiera (Stefano; verifica dei dati di Filippo)
- Cosa: il 27/11 la prof ha chiesto "dottorandi insieme ai ricercatori" nell'input lavoro.
  Filippo ha verificato che phd (STUDENTS ENROLLED IN PHD PROGRAMMES, ANVUR) è già nel
  teaching_panel, completa e senza zeri; 05 crea lag_log_phd. Decisione del gruppo: un solo
  input research staff = docenti + assegnisti + dottorandi in t−1 (deviazione 14).
  - 12: frontiera principale con research staff e costi deflazionati; ap, test .fast, stimatore
    e intervalli rifatti con la stessa regola e lo stesso seed. Legenda di fig_12 su tre colonne.
  - 13: varianti R1–R7 con il nuovo input; nuove R8 (docenti, dottorandi e costi come tre input)
    e R9 (solo docenti, vecchia principale). Input ed etichette letti da 12.
  - 10: colonna (8) = (6) + lag_log_phd, solo robustezza (il dottorato può essere confondente o
    mediatore). 07: phd nei mancanti, nelle descrittive e nelle note dati. 16: nodo PhD students
    con frecce tratteggiate da reputazione, dimensione e studenti, e verso le pubblicazioni.
- Perché: l'input della frontiera misura la capacità di ricerca, che include assegnisti e
  dottorandi; l'esposizione resta studenti/docenti perché misura la didattica. Un solo input
  aggregato tiene p + q = 3 con n = 183.
- Risultato (vecchio → nuovo):
  - test .fast invariati: convessità e CRS non respinti a 10/5/1% → DEA CRS in entrambi i casi;
  - Farrell mediano 1.310 → 1.388 (per anno 1.254 / 1.310 / 1.404 → 1.283 / 1.404 / 1.470);
  - efficienti 3 → 4: da Catanzaro 2021, Molise 2021, Bari Politecnico 2022 a Foggia 2021,
    Insubria 2021, L'Aquila 2021, Molise 2021;
  - ampiezza mediana dell'IC95 0.071 → 0.086; intervalli instabili (m < 10) 45 → 51
    (16 / 18 / 17 per anno, 31 atenei); m mediano 25 → 15;
  - ap: sempre 13 atenei-anno (ora di 6 atenei). Entrano Milano 2022, Milano Politecnico 2022 e
    2023, Bologna 2021; escono Napoli Federico II (3 anni) e Verona 2023. Stacchi maggiori a 3
    (0.068) e 4 (0.041) eliminazioni (prima 1 e 4);
  - Spearman nuova vs vecchia classifica: 0.838 (R9 riproduce esattamente la vecchia principale);
  - robustezze: R1–R3 Spearman 0.99–1.00, mediane 1.28 / 1.29 / 1.27; R4 1.418 (0.997);
    R5 1.332 (0.954); R6 1.377 (1.000); R7 FDH, 65 efficienti su 174 (37%), 1.040 (0.830);
    R8 DEA CRS, 6 efficienti, 1.293 (0.890); R9 1.310 (0.838);
  - bootstrap della convessità (NREP 1000): p = 0.641 / 0.648 → 0.851 / 0.363;
  - OLS: (6) 0.011 (SE 0.350) invariata; (8) carico −0.077 (0.333), lag_log_phd 0.141 (0.100),
    R² within 0.110. Colonne 1–7 identiche.
  - Note: le elasticità NHN_Z (0.717, 0.302, somma 1.020) usano i soli docenti: per la nuova
    frontiera sono un'indicazione da una specificazione diversa, non una conferma del test RTS.
- Verifica: esecuzione completa da sessione pulita (RUN_SENSITIVITY = TRUE), exit code 0,
  8 controlli superati; campione, 06, colonne 1–7 di 10 e tabelle di 08, 09, 11 (tranne le note)
  identici. Figure di 12, 13, 15 e 16 controllate a vista (in fig_13 allargato il margine sinistro).
- Problemi: nessuno.

28 novembre 2026 – Controllo in sola lettura: perché le classifiche cambiano con il research staff (Stefano)
- Cosa: confronto tra la nuova principale (research staff + costi) e la vecchia (solo docenti,
  = R9) sui file di output, senza modificare script né output. Quota = (assegnisti +
  dottorandi) / docenti in t−1: mediana 0.78 (quartili 0.64–0.99).
- Perché: capire lo Spearman 0.838 tra nuova e vecchia classifica e verificare che non sia un errore.
- Risultato:
  - le classifiche si spostano soprattutto in base alla quota: Spearman tra variazione di rango
    (positiva = sale) e quota −0.81 (assegnisti −0.67, dottorandi −0.73); variazione media di
    rango per terzili di quota +22 / +7 / −29. Scendono di più Milano Politecnico (2021–2023,
    quota 1.8–2.0, fino a −109 posizioni), Torino Politecnico, Trento e Roma Tor Vergata 2022
    (quote 1.3–2.0); salgono di più Messina, Palermo, Catania, Bari, Foggia e Basilicata
    (quote 0.35–0.61, fino a +75 posizioni);
  - frontiera: escono Bari Politecnico 2022 (quota 1.13, 90° percentile; Farrell 1.052) e
    Catanzaro 2021 (quota 0.89, 63° percentile; Farrell 1.004, uscita di misura, con il costo per
    unità di staff più alto del gruppo, 0.070 contro una mediana di 0.036). Entrano Foggia 2021
    (quota 0.35, la più bassa), L'Aquila 2021 (0.58) e Insubria 2021 (0.64), tutte sotto la
    mediana; Molise 2021 resta (0.55). Chi ha pochi assegnisti e dottorandi per docente vede
    crescere meno il proprio input rispetto agli altri;
  - efficienza (1/λ) e lag_log_teaching_load: Spearman pooled +0.007 (vecchia) e −0.037
    (nuova), p = 0.92 e 0.62; per anno da −0.09 / +0.02 / +0.02 a −0.15 / −0.05 / −0.05.
    Relazione quasi nulla con entrambi gli input, forma a gobba invariata (mediana più alta nel
    2° quintile del carico). La quota è quasi incorrelata con il carico (+0.05);
  - outlier di ap: cambiano ai margini della regola meccanica. Milano Politecnico 2022–2023
    (quota la più alta) e Bologna 2021 entrano perché con il research staff diventano tra i più
    grandi (rango per dimensione 30 e 22 → 13 e 10; 8 → 6); Milano 2022 (quota 0.79) entra per
    dimensione e pubblicazioni, accanto a Milano 2021 e 2023 già segnalati. Napoli Federico II
    (quota 0.61–0.82) e Verona 2023 escono: erano già casi al limite (1–4 insiemi di
    eliminazione su 12). Bologna 2021 e Milano Politecnico entrano con 1–2 apparizioni.
    Restano i casi centrali (Sapienza, Bologna 2022–2023, Padova, Milano 2021 e 2023, Torino 2023);
  - nessun segnale di errore: research staff = docenti + assegnisti + dottorandi; docenti e
    costi identici tra le due versioni; la quota spiega la variazione di log λ (Spearman 0.94).
- Interpretazione: l'efficienza "solo ricerca" dipende dalla definizione dell'input lavoro;
  nel report R9 va tenuta accanto alla principale. La relazione descrittiva con il carico
  didattico non cambia.
- Limite da dichiarare: assegnisti e dottorandi sono spesso finanziati da progetti di ricerca,
  quindi in parte potrebbero essere un risultato della ricerca e non solo un input (ruolo
  ambiguo, come nel DAG di 16).
- Problemi: nessuno.

28 novembre 2026 – Idea B: efficienza condizionata al carico didattico (g4/14) (Stefano)
- Cosa: nuovo script g4/14_conditional_efficiency.R, sempre eseguito tra 13 e 15 (deviazione 15).
  Dati, input (research staff e costi deflazionati), output e stimatore (DEA CRS) letti da 12;
  Z = lag_log_teaching_load. Efficienza condizionata con dea documentata e XREF/YREF = atenei-anno
  con |z_j − z_i| <= h; R = λ(x,y|z)/λ(x,y). Bandwidth: bw.SJ(Z) = 0.080 × √5 (semiampiezza
  Epanechnikov) × (1 + 183^(−1/3)) = 1.176 → h = 0.211; prove con h × 0.5 e h × 2. Due flag
  (< 10 vicini, < 5 altri atenei). test.sep.cont.fast (ESTIMATOR 3, NSPLIT 1000, seed 20261122).
  Figura fig_14 in bianco e nero, curve loess e banda bootstrap per ateneo (B = 999).
  Inoltre: fig_13 con pannello sinistro più largo (titolo dell'asse intero); link a 14 in 15.
- Perché: Stefano ha deciso di fare comunque l'idea B, senza interruttore.
- Verifiche su FEAR prima di scrivere lo script (help, docs/, prove nello scratchpad):
  - nessuna funzione documentata per l'efficienza condizionata; le interne dea.cond, fdh.cond e
    bw.condeff non hanno help. dea.cond coincide con dea + XREF/YREF sulla finestra (differenza
    massima 7e-15); fdh.cond fa chiudere R; bw.condeff altera la memoria di R e dà sempre
    h = 2.15. In 14: dea.cond solo come controllo sotto RUN_SENSITIVITY, le altre due mai;
  - test.sep.cont e test.sep.cont.fast con NSPLIT = 1 non riescono a ottimizzare la bandwidth
    (0 su 30 seed, anche su dati simulati); con NSPLIT > 1 la versione .fast funziona sui dati
    simulati (0 rifiuti su 5 senza effetto di Z, 5 su 5 con un effetto forte). Il test sceglie
    una bandwidth sua: un solo esito per le tre h.
- Risultato (h × 0.5 / h / h × 2):
  - vicini medi 49.0 / 91.7 / 149.1; altri atenei medi 22.9 / 36.0 / 52.5;
  - < 10 vicini: 8 / 5 / 0; < 5 altri atenei: 8 / 5 / 0 (a h: Bergamo 2021 e 2022, Napoli
    L'Orientale 2021 e 2022, Perugia Stranieri 2023, che ha un solo vicino, se stessa);
  - mediana di R 0.943 / 1.000 / 1.000; λ condizionato = 1 nel 8.2% / 4.4% / 2.2%;
    R = 1 (stessa efficienza) nel 23% / 54% / 89% delle osservazioni;
  - curva a gobba rovesciata per tutte le h: R ≈ 1 tra Z ≈ 3.2 e 3.5, cala agli estremi
    (curva a h: 0.93 al 10° percentile di Z, 0.99 alla mediana, 0.96 al 90°); con h × 2 è
    quasi piatta (0.80 al minimo di Z, 1.00 al centro, 0.79 al massimo). Le cadute agli
    estremi poggiano su poche osservazioni con finestre piccole e unilaterali (effetto di bordo);
  - separabilità non respinta a 10%, 5% e 1%;
  - senza i 3 atenei umanistici (solo loess sugli stessi R, nessuna nuova stima): nel tratto
    comune di Z la curva quasi non cambia (differenze ≤ 0.05, le più grandi a Z massimo); la coda sinistra (Z < 2.89)
    esiste solo per Perugia Stranieri 2023 e sparisce.
  - Lettura: nessun segno chiaro che il carico didattico sposti la frontiera della ricerca; la
    gobba è in buona parte un effetto meccanico dei bordi. Descrizione condizionata, non effetto.
- Verifica: esecuzione completa da sessione pulita (RUN_SENSITIVITY = TRUE), exit code 0, 8
  controlli superati; controllo con dea.cond superato; tabelle 07–13 e copia del project panel
  identiche byte per byte a prima; cambiano solo fig_13, l'indice HTML di 15 e la data interna
  dei PDF di 15 e 16 (PNG identici). template/ e docs/ invariate.
- Problemi: nessuno. Da fare: frase esatta di Daraio e Simar (2007) sulla lettura del rapporto
  in output; parere della prof sull'idea B (chiuso il 29/11, vedi sotto).

29 novembre 2026 – Risposta della prof e 14 come versione semplificata e descrittiva (Stefano)
- Cosa: la prof ha risposto alla mail il 28/11 alle 23:47: si possono fare tutte le analisi,
  comprese quelle descrittive; per la parte non parametrica le misure condizionali con
  Z = carico didattico sarebbero più appropriate, ma i programmi per calcolarle non sono
  implementati in R, quindi suggerisce di citarle come possibile estensione futura.
  Decisione del gruppo: 14 resta, presentato come versione semplificata e descrittiva.
  Modifiche solo ai testi:
  - 14: intestazione, nuova nota "Scope" (finestra uniforme su Z, dea documentata con insieme
    di riferimento ristretto, bandwidth globale Sheather-Jones con il fattore di Daraio e
    Simar; bandwidth condizionali dai dati (Badin, Daraio e Simar 2010), kernel lisci e
    inferenza sul rapporto come estensione futura); regola di lettura con la definizione in
    output di Badin, Daraio e Simar (2012) (dispensa, §18): R(x,y|z) = λ(x,y|z)/λ(x,y) <= 1
    misura lo spostamento locale della frontiera dovuto a Z; nota sulla banda riscritta ("the
    band reflects resampling of universities only and ignores the estimation error in R");
  - fig_14: titolo "(simplified, descriptive)" e piè di pagina su quattro righe;
  - 15: frase su 14 nell'indice HTML;
  - nota alla prof, CLAUDE.md (deviazione 15, Stato, Decisioni aperte, Prossimi passi), README.
- Perché: allineare la presentazione di 14 alla risposta della prof.
- Verifica: rieseguito solo 14 (RUN_SENSITIVITY = TRUE), poi run_all_g4.R --presentation-only
  per 15 e 16. table_14_conditional_efficiency.csv, table_14_curve.csv e table_14_summary.csv
  identiche al commit ee54bf5 (a parità di fine riga); cambiano solo table_14_notes.csv, fig_14,
  l'indice HTML di 15 e la data interna dei PDF di 15 e 16. sessionInfo.txt resta quello
  dell'esecuzione completa del 28/11.
- Punti chiusi: la regola di lettura si cita da Badin, Daraio e Simar (2012), non serve più la
  frase di Daraio e Simar (2007); parere della prof sull'idea B ricevuto.
- Problemi: nessuno.

29 novembre 2026 – Esecuzione finale, audit di chiusura e ultime decisioni (Stefano)
- Cosa: chiusura del codice (tranne la visual analytics del 1° dicembre).
  - Esecuzione finale: run_all_g4.R da sessione pulita (Rscript 4.5.3 --vanilla,
    RUN_SENSITIVITY = TRUE), exit code 0 in 1070 s, 8 controlli superati. Dopo le correzioni
    dell'audit, di nuovo da sessione pulita: exit code 0 in 1000 s, 8 controlli superati;
    sessionInfo.txt del 29/11 alle 02:58 (R 4.5.3, sfa 1.2.0, FEAR 5.0). Le 36 tabelle sono
    identiche byte per byte tra le due esecuzioni e alla precedente. Poi solo
    --presentation-only per un'etichetta di fig_15_robustness.
  - Audit di chiusura in sola lettura, sette punti:
    a. riproducibilità OK: template/ e docs/ con MD5 uguali al primo commit (21 file su 21),
       nessun percorso assoluto, nessun .RData, set.seed prima di ogni procedura casuale;
    b. coerenza OK: i numeri di CLAUDE.md, README, nota alla prof e diario coincidono con gli
       output;
    c. etichette OK: nessun "faculty" come input principale, "DEA CRS" solo generato da 12;
    d. figure: corrette la legenda di fig_11 (attraversata dalla linea OLS) e le etichette di
       fig_15_robustness (attraversate dalle linee tratteggiate); nessun rosso/verde;
    e. script: aggiunti input e output nelle intestazioni di g4/09–16, corretto un commento di
       13 (R1–R9); nessun codice morto né file temporaneo;
    f. README: aggiunti l'ordine degli script, la durata (circa 18 minuti) e il file di audit;
    g. registro: nuova deviazione 16 (03, 04 e 00_first_steps del kit non eseguiti).
  - Decisioni del gruppo:
    - idea A: si discute solo nel testo del report, come chiede la card; non si stima;
    - tre atenei umanistici: restano nel campione principale (DEA CRS), coerente con
      l'indicazione della prof del 27/11 ("università umanistiche penalizzate"). R7 (senza di
      loro: FDH, 37% efficienti, Spearman 0.83) va in evidenza nel report come limite di misura
      (copertura Scopus delle monografie in italiano); la verifica di copertura va nella
      richiesta di dati. Non restano decisioni aperte sul metodo.
  - Prossimo passo: visual analytics martedì 1 dicembre con l'approccio del seminario. Con il
    notebook del seminario in una cartella separata che legge solo output/tables la pipeline R
    non cambia; un'altra esecuzione completa serve solo se si aggiunge uno script in g4/.
- Perché: chiudere la pipeline con un'esecuzione pulita e documentata prima del report.
- Problemi: nessuno. Nessuna correzione ha toccato stime o metodi.

29 novembre 2026 – Visual analytics pronta per il 1° dicembre (Stefano)
- Cosa: nuova cartella va/, fuori dalla pipeline R.
  - Notebook Colab va/PEA_G4_visual_analytics.ipynb (35 celle) con l'impostazione del seminario
    di Angelini del 27/11 (helper ripresi e citati) e tre viste: 1) efficienza contro carico con
    slider per anno; 2) brush su efficienza contro pubblicazioni e profilo calcolato dal codice;
    3) ranghi R9 contro research staff sui 61 atenei (mediane 2021–2023), con critica e
    classificazione delle affermazioni dell'AI.
  - Aggiunte rispetto al seminario: controllo automatico di colori non grigi e titoli causali con
    riparazione da parte dell'AI; prova di disegno con vl-convert; selezioni e form salvati per una
    replica identica senza AI (replay); export di PNG, specifiche e va_provenance.csv.
  - va/build_va_inputs.py crea va/data/pea_g4_va_inputs.zip (6 file di output + MANIFEST con MD5;
    zip riproducibile). Copia identica del notebook del seminario in va/reference/ (MD5 uguale).
- Perché: sezione 5 del report (visual analytics con l'AI), senza toccare la pipeline R.
- Verifica: test locale in un ambiente virtuale nello scratchpad (altair 6.2.2, vl-convert 1.9.0).
  Modalità test_fixture (risposte scritte a mano, "test fixture, not AI output") e replay passate
  dall'inizio alla fine; 7 PNG di prova; il controllo delle regole intercetta un colore rosso e un
  titolo causale messi apposta nella fixture; messaggio chiaro se il provider colab non risponde.
- Problemi: Altair 6 riscrive i parametri di selezione dentro i layer in una forma che Vega rifiuta
  ("Duplicate signal name"); risolto disegnando la specifica così com'è scritta. Il PNG di un grafico
  con brush o click mostra lo stato iniziale, non la selezione: le selezioni compaiono nei grafici
  costruiti dopo (profilo, giro 2).

29 novembre 2026 – Tabelle descrittive, ritocchi alle figure, freccia nel DAG (Stefano, richiesta di Filippo)
- Cosa (deviazione 17; nessuna nuova stima):
  - g4/15: tre tabelle descrittive dalle mediane 2021–2023 per ateneo usate per i quadranti:
    table_15_quadrant_profiles (quadranti + totale), table_15_efficiency_load (Spearman efficienza
    contro carico pooled e per anno; mediana per quintile del carico), table_15_efficiency_correlates
    (Spearman tra atenei con carico e quote 2018; n = 60 per le quote, Siena Stranieri senza quote).
    p-value asintotici (exact = FALSE, ci sono pareggi a 1), indicativi.
  - fig_14: curve e banda solo dove la finestra ha almeno 5 atenei (h × 0,5: Z 2,87–3,79;
    h: 2,73–3,90; h × 2: tutto); colonna di testo excluded_from_figure in table_14_curve.csv;
    etichette di Perugia Str. 21 e 22 e Siena Str. 23 spostate sotto le curve con una linea guida.
  - fig_15_robustness: la frase dei simboli è costruita dagli stimatori presenti (DEA CRS e FDH),
    non più "square = DEA VRS". Tolte le note "Source: g4/…" dalle figure di 15 e l'ultima riga
    di fig_16 (nomi di file); le fonti restano nelle tabelle di note, nel README e in
    results_for_report.md.
  - g4/16: freccia Prior reputation -> Faculty F (assunzioni e promozioni dipendono dalla forza di
    ricerca precedente: booklet p. 3, card del gruppo 2, "Main threat"); nuova nota sul percorso
    non causale carico <- docenti <- reputazione -> pubblicazioni. 17 frecce, aciclicità verificata.
- Risultati (coincidono con i valori calcolati da Filippo):
  - quadranti (atenei / efficienza / pubblicazioni / S/F / (ass.+dott.)/docenti / medicina /
    umanistica): grandi ed efficienti 19 / 0,784 / 3.596 / 27,5 / 0,85 / 0,183 / 0,097; piccoli ed
    efficienti 12 / 0,880 / 1.280,5 / 31,0 / 0,75 / 0,183 / 0,111; grandi meno efficienti 12 /
    0,691 / 3.844,5 / 31,3 / 0,98 / 0,184 / 0,112; piccoli meno efficienti 18 / 0,567 / 700,5 /
    28,3 / 0,66 / 0,036 / 0,151 (S/F in t−1);
  - efficienza contro carico: pooled −0,037 (p 0,62); 2021 −0,151 (0,25); 2022 −0,053 (0,69);
    2023 −0,054 (0,68); quintili 0,696 / 0,744 / 0,736 / 0,728 / 0,698;
  - tra atenei: carico −0,08 (n 61, p 0,54); medicina +0,46 (n 60, p < 0,001); ingegneria/fisica
    +0,08 (0,56); umanistica −0,54 (p < 0,001). Lettura prudente: l'efficienza va con le discipline
    più che con il carico, ma può riflettere pratiche di pubblicazione e copertura Scopus.
- Verifica: esecuzione completa da sessione pulita (Rscript 4.5.3 --vanilla, RUN_SENSITIVITY =
  TRUE), exit code 0, 1068 s, 8 controlli superati, messaggi del log identici alla precedente.
  Confronto con 436e06e (fine riga ignorati): 40 tabelle identiche, comprese tutte quelle di 07–14
  e le 6 già esistenti di 15; table_14_curve cambia solo per la colonna nuova; cambiano
  table_16_dag_edges, table_16_dag_notes e l'indice HTML. Zip della visual analytics: cambiato solo
  sessionInfo.txt (data della nuova esecuzione), zip ricostruito; test test_fixture passato (20 s,
  7 PNG). results_for_report.md rigenerato: sezioni 3.3 e 4.5, data in testa, didascalia di fig_14.
- Problemi: nessuno.

30 novembre 2026 – Visual analytics: prova in Colab e tre correzioni (Stefano)
- Prova: notebook eseguito tutto in Colab con Gemini (PROVIDER "colab"), dall'inizio alla fine.
  Le 10 risposte del log di provenienza sono "answer (colab)": chiamate vere. L'export della prova
  è in va/_rehearsal_2026-11-30/va_outputs.zip, solo come prova: non va consegnato
  (.gitignore: va/_rehearsal_*/). Brush e click della prova risultano "typed in the form":
  martedì controllare che la fonte della selezione sia "chart".
- Cosa (solo il notebook e la fixture di test; g4/, master e output/ non toccati; nessuna stima):
  1. fig 3b vuota (solo assi): describe_table descriveva all'AI la colonna booleana "selected"
     come testo ['False', 'True'], mentre i dati arrivano come true/false; la scala della specifica
     non trovava i valori e i punti restavano nel disegno senza riempimento né bordo. Ora: colonna
     di testo picked ("Picked" / "Other") e contratto CONTRACT_3B (tutti gli atenei, grigi gli
     altri, neri con etichetta i scelti); i booleani sono descritti come true/false JSON. Nuovo
     controllo del codice sul disegno SVG di Vega: punti visibili >= 61 ed etichette per tutti e
     solo gli atenei scelti, altrimenti il problema torna all'AI come le altre regole.
  2. fig 2a: l'elenco collegato mostrava tutti i 61 atenei con etichette sovrapposte. Il contratto
     chiede il filtro {"param": "brush", "empty": false}, "height": {"step": 14} e le legende sotto
     (orient "bottom"); un controllo lo verifica. Nel prompt di sistema nuova regola: legende sotto
     o fuori dall'area dei dati (e controllo generale contro le legende sopra i dati). Il PNG
     statico non ha brush (l'elenco sarebbe vuoto): dopo la lettura della selezione il codice
     riesporta il PNG di fig 2a con il brush e l'anno scelti dal gruppo; la specifica salvata
     resta quella dell'AI.
  3. Classificazione delle frasi dell'AI: valore predefinito "(to classify)" invece di "needs more
     data". Prima dell'export avviso chiaro (e riga nel log di provenienza), senza bloccare, se
     resta una frase "(to classify)" o un'osservazione o nota vuota.
  - Chiamate all'AI: in modalità live (colab, gemini, …) nessuna cache viene letta, ogni chiamata è
    nuova, quindi i contratti cambiati partono come nuove richieste. In più la cache di replay
    salva l'MD5 di ogni prompt e il replay rifiuta una risposta registrata per un prompt diverso.
- Verifica: test locale nello scratchpad (altair 6.2.2, vl-convert 1.9.0). Modalità test_fixture
  dall'inizio alla fine (27 s, 7 PNG): le prime risposte della fixture per fig 2a e 3b violano i
  nuovi contratti apposta e vengono intercettate e riparate alla seconda; avviso finale con 11 frasi
  "(to classify)" e 5 note vuote. Controllo a vista: fig 2a con 16 atenei-anno nel brush (2021) e
  legenda sotto; fig 3b con 61 atenei visibili e 4 scelti etichettati. Prova delle chiamate:
  in colab con la cache della prova accanto al notebook, 0 risposte lette dalla cache e 2 chiamate
  al provider su 2; replay con prompt cambiato rifiutato. Zip dei dati invariato.
- Da sapere: fig 3c ha lo stesso elenco collegato con tutti gli atenei finché non si fa il brush
  (non corretto: non era tra le correzioni richieste).

30 novembre 2026 – Visual analytics: fig 3c e sorgente delle selezioni in Colab (Stefano)
- Cosa (solo notebook, fixture, README e diario; g4/, master, output/ e zip dei dati invariati):
  1. fig 3c come fig 2a: contratto con lista solo degli atenei nel brush (filtro con
     "empty": false), altezza adattiva ("step": 14) e legenda sotto, con controllo e riparazione.
     Nuova cella di lettura del brush di fig 3c (cell-29b, MANUAL_BRUSH_3C come alternativa); dopo
     la lettura il PNG di fig 3c è ridisegnato con il brush del gruppo. parse_ranges accetta numeri
     negativi ("rank_change: -35--5").
  2. Selezioni "typed in the form" nella prova. Controlli:
     - prima ipotesi non confermata: enable_custom_widget_manager() è chiamata con le parentesi
       nella cella di installazione, prima di ogni grafico, come nel notebook del seminario; la
       lettura è già in celle separate (18 dopo 16, 25 dopo 24). Tempi della prova: lettura del
       brush 37 s dopo il grafico, lettura dei click 8,5 minuti dopo: non era un "Run all".
     - catena controllata in locale per fig 2a e 3a: JupyterChart registra brush e pick, Vega-Lite
       crea i segnali brush e pick al livello più alto, il JavaScript di Altair li ascolta e li
       manda a Python (save_changes). Nessun difetto trovato; in Colab non si può provare da qui,
       e non risulta un problema noto e documentato di Colab.
     - causa trovata per fig 3c: JupyterChart legge solo i params al livello più alto
       dell'oggetto Altair; Altair li solleva da hconcat e layer, non da un facet dentro un
       vconcat, quindi il brush di fig 3c non era registrato. Corretto (register_selections:
       aggiunge le selezioni annidate solo all'oggetto Python; la specifica disegnata resta
       quella scritta).
     - il log non diceva la verità: nella prova brush e scelte erano i valori predefiniti del
       form (MANUAL_BRUSH e la top 10), registrati come "typed in the form" e come Human.
     Esito: per fig 2a e 3a la lettura dal grafico in Colab non è verificabile da qui e va
     considerata non affidabile; il form resta come alternativa, reso chiaro. La cella di lettura
     stampa e registra la sorgente: "chart", "form" (valori scritti dal gruppo) o "form default"
     (valori predefiniti, registrati come Code), con il motivo quando dal grafico non arriva nulla
     (grafico statico, selezione non registrata, nessun valore ricevuto) e la frase "Se la sorgente
     stampata è 'form', copiate nel form i valori che avete selezionato sul grafico". Nella cella
     "Come usarlo martedì" nuova riga su come fare la selezione e controllare la sorgente.
- Verifica: test test_fixture dall'inizio alla fine (7 PNG); la prima risposta della fixture per
  fig 3c viola apposta il contratto ed è riparata alla seconda; fig 3c controllata a vista (lista
  con gli 11 atenei del brush salvato, legenda sotto). Selezioni registrate da JupyterChart: fig 2a
  brush, fig 3a pick, fig 3c brush (anche con le specifiche reali della prova). Messaggi delle
  sorgenti provati in modalità live simulata (chart / form / form default).
- Martedì: dopo ogni selezione leggere la sorgente stampata; se è "form" o "form default"
  copiare nel form i valori scelti sul grafico e rieseguire la cella.

30 novembre 2026 – Visual analytics: notebook congelato per la consegna (Stefano)
- Cosa (solo notebook e fixture; nessuna logica cambiata): la cella "Come usarlo martedì" è
  sostituita da "How to run" in inglese neutro; tolti dal notebook i riferimenti a martedì, ai
  tempi, a date di lavoro interne e le frasi in italiano (anche nei messaggi degli helper); fig 3c:
  etichette di unstable accorciate in "Unstable (m < 10)" e "Stable" (la legenda era tagliata),
  aggiornati dizionario dei dati e fixture.
- Verifica: test test_fixture dall'inizio alla fine senza errori (7 PNG); legenda di fig 3c intera.
- Notebook VA congelato il 30/11. Martedì 1/12: esecuzione in gruppo in Colab (provider colab) con
  osservazioni, selezioni e classificazioni delle frasi dell'AI. Ruoli e tempi (tolti dal
  notebook): una persona esegue le celle e scrive nei form, le altre due leggono i grafici e
  decidono; circa 1 ora e 40 minuti. Dopo: copiare va_outputs.zip in va/, scrivere la Sezione 5 di
  results_for_report.md, tag v1.0-report.

1 dicembre 2026 – Visual analytics: sessione in gruppo in Colab (Filippo)
- Cosa: esecuzione completa di va/PEA_G4_visual_analytics.ipynb in Colab con PROVIDER "colab"
  (Gemini di Colab; modello non indicato: "(default)" in versions.txt), input
  va/data/pea_g4_va_inputs.zip (R run 29/11 17:26, MD5 controllati). Sessione 14:27–15:00 ora di
  Colab (UTC; 15:27–16:00 in Italia), export finale alle 15:00:18 UTC. Gli export precedenti della
  stessa sessione non sono usati.
- Selezioni (tutte lette dal grafico: "(chart)" nella provenienza):
  - View 2: brush sul 2021, pubblicazioni 216–1.532 ed efficienza 0,84–1,02 → 9 atenei: Bari
    Politecnico, Basilicata, Catanzaro, Foggia, Molise, Napoli Parthenope, Piemonte Orientale,
    Roma Foro Italico, Sannio (profilo: 9 contro 52);
  - View 3: 6 atenei scelti sul grafico a pendenza (Basilicata, Catania, L'Aquila, Milano
    Politecnico, Torino Politecnico, Trento); brush di fig 3c su 3 (Milano Politecnico, Torino
    Politecnico, Trento).
- Giudizi sulle frasi dell'AI (nessuna frase ancora da classificare): View 2, frase 2
  "misleading" (ripete il criterio della selezione), le altre 4 "verified"; View 3, tutte e 6
  "verified". Note del gruppo in NOTE_View2, NOTE_View3_R1 e NOTE_View3 (va_selections.json).
- Correzione tracciata: OBS_View1_3 alle 14:30 diceva che tra 2021 e 2023 il carico ritardato
  sale; corretta alle 14:59: la nuvola scende (efficienza più bassa rispetto al 2021, che definisce
  la frontiera pooled; vedi R1–R3 di g4/13) e si sposta un po' a sinistra (carico più basso).
  Entrambe le versioni restano nella provenienza.
- Controlli prima del commit (Claude, sola lettura): zip con i 17 file attesi; provider colab;
  nessuna chiave umana vuota, "(empty)" o "(to classify)"; cache con provider colab, recorded
  2026-12-01 15:00 e r_run 2026-11-29 17:26, uguale al MANIFEST; notebook senza output, codice
  identico al notebook congelato del 30/11, cambiano solo i valori dei moduli (4 celle), uguali a
  va_selections.json; nessun file di test_fixture.
- File: contenuto dello zip in va/ (va_provenance.csv, va_replay_cache.json, va_selections.json,
  versions.txt, figures/ con 7 PNG, specs/ con 6 .vl.json); notebook sostituito con quello salvato
  da Colab (stesso codice, formato JSON di Colab: per questo il diff è grande). Pipeline R e
  output/ invariati.
- Difetto trovato nel notebook: l'ultima cella controlla solo le chiavi già registrate. Se una
  cella di claim check non viene eseguita, l'export dice "Every AI sentence is classified" anche se
  mancano giudizi. Nella provenienza c'è un export alle 14:56:15, prima che i claim di View 2
  fossero registrati (14:58:59); l'export finale li contiene tutti. Correzione da fare: confrontare
  con l'elenco delle chiavi attese (OBS_View1_1–3, CLAIM_View2_1–5, NOTE_View2, NOTE_View3_R1,
  CLAIM_View3_1–6, NOTE_View3). Non ancora corretto (notebook congelato).
- Da fare: replay del notebook (PROVIDER "replay") per verificare che riproduca la sessione;
  correzione del controllo finale dell'export; Sezione 5 di results_for_report.md; tag v1.0-report.

1 dicembre 2026 – Revisione finale del report contro il commit 1632820 (Stefano, con Claude)
- Cosa: richieste S1–S9 della revisione ("ogni numero del report deve uscire da una tabella
  prodotta da uno script"); nessuna stima nuova (deviazione 18).
  - S1/S2 (g4/15): table_15_inputs_outputs_by_year.csv e table_15_university_inputs.csv.
  - S3 (g4/07): table_07_simulation.csv dai risultati salvati dal kit in output/template_run/.
  - S4 (g4/07): dottorandi non inclusi negli iscritti (ANVUR iC00d: L, LMCU, LM); nuova voce
    "Reference dates" (schede indicatori ANVUR, controllo su Tuscia e Iuav fatto dal gruppo).
  - S5 (g4/10): riga "Target" -> "Resources" ("adjusts for prior resources" con i costi).
  - S6 (g4/15): nota di fig_15_efficiency_vs_load: "Intervals lie at or below the point" (asse
    1/Farrell; "at or" perché in 60 casi su 183 il limite inferiore Farrell coincide con la stima).
  - S7 (g4/16): sottotitolo "publications in year t"; nodo costi = esercizio t−1; nuova freccia
    capacità -> costi, per coerenza con "prior resources"; S -> C canale residuo; note riscritte.
  - S8: deviazione 18, README, results_for_report.md (dottorandi, date, costi, simulazione,
    nuove tabelle, conteggi del DAG).
- Perché: i costi dell'esercizio t−1 precedono in gran parte le iscrizioni dell'a.a. t−1/t, quindi
  il controllo sui costi aggiusta per risorse precedenti e non "a risorse fisse"; la nota della
  figura confondeva la scala Farrell con quella 1/Farrell.
- Risultato: esecuzione completa da sessione pulita (Rscript 4.5.3 --vanilla, RUN_SENSITIVITY =
  TRUE), exit code 0, 1110 s, 8 controlli superati, sessionInfo.txt del 1/12 alle 17:50. Confronto
  con le tabelle precedenti: 38 identiche byte per byte; cambiano solo table_07_data_notes (righe
  4–5), table_10_ols_long/wide e table_15_ols_results (solo l'etichetta: numeri identici),
  table_15_presentation.html e table_16_dag_*; 3 tabelle nuove. Figure: cambiano i PNG solo di
  fig_15_efficiency_vs_load e fig_16_causal_dag; negli altri PDF cambia solo la data di creazione.
- Simulazione: NHN (esempio A) codice 0; NHN_Z (esempio B) codice 52
  (ABNORMAL_TERMINATION_IN_LNSRCH) anche dopo il riavvio del kit: stime vicine ai valori veri
  (support −0,353 contro −0,4, SE 0,040), ma la convergenza non è certificata. Da dire nel report.
- Visual analytics: zip degli input non ricostruito. I 5 file di dati coincidono con il MANIFEST
  (MD5); diverso solo sessionInfo.txt (lo zip contiene quello del 29/11, usato nella sessione).
  Notebook non toccato (difetto del controllo dell'export ancora aperto).
- Problemi: il repository GitHub risulta pubblico (API senza login: 200). Da rendere privato da
  Settings su GitHub (gh non è installato sul PC di Stefano).

## Note sui risultati (dagli output del 22 novembre 2026)
- Interpretazione del coefficiente (10 e 06): con lag_log_faculty sempre presente, il coefficiente
  di log(S/F) coincide con quello di log S a docenti fissi, cioè l'intervento scelto ("più studenti
  a docenti fissi"). I target senza/con costi sono rispettivamente totale a docenti fissi
  e a docenti/spesa fissi, solo sotto ipotesi identificative non dimostrate. Il canale
  più studenti → più tasse → più spesa resta un'ipotesi temporale da verificare.
- Campione di 06: 180 righe, 60 università; esclusa Siena Stranieri (mancano le quote 2018).
- Coefficiente OLS di 06: 0.011 (SE cluster 0.350, IC95 circa [-0.69, 0.71], df = 59).
  Non va descritto come "zero" ma come stima molto imprecisa.
- Variazione dell'esposizione: SD totale 0.229, SD al netto di effetti università e anno 0.037
  (calcolate con n-1). Da mostrare in 08/09: è il punto 5 dello standard.
- SFA NHN (esposizione nella frontiera): Hessiana non definita positiva (errori standard 0 / Inf).
  L'ipotesi "wrong skewness con sigma_u vicino a zero" NON è confermata:
  - sigma_u = 0.359, sigma_v = 0.038, lambda = 9.37;
  - logLik NHN = 41.15 contro logLik OLS (confine sigma_u = 0) = 37.11;
  - eppure l'asimmetria dei residui OLS della stessa specificazione è positiva (+0.149).
  Quindi la soluzione è lontana dal confine sigma_u = 0, ma la verosimiglianza è piatta,
  con sigma_v piccolo e lambda grande. Da riportare tra le diagnostiche (punto 4);
  da verificare la sensibilità ai valori iniziali. Non preferire NHN_Z solo perché converge
  senza avvisi.
  Verificato con g4/11: la logLik della NHN cresce sempre verso σ_v → 0 (frontiera deterministica,
  valore circa 47.85); non trovato un massimo interno affidabile nelle prove effettuate;
  la soluzione di 06 è un punto della salita esplorata. La NHN con il
  carico nella frontiera non è identificata bene: la soluzione al confine è una diagnostica,
  non un risultato.
  Un sigma_u grande può includere differenze stabili tra atenei non catturate dalle quote 2018
  (problema dell'eterogeneità nei panel). Possibile estensione: 04_panel_extension.R (TRE/Mundlak).
  Gli errori standard della SFA sono basati sul modello, non clusterizzati per ateneo
  (commento del prof in 06): anche quelli di NHN_Z vanno letti come ottimisti.

## Passi completati e decisioni di gruppo (fino al 23 novembre 2026)
Da decidere con il gruppo:
- priorità: cartella condivisa su OneDrive, così si lavora su un'unica versione;
- divisione dei compiti;
- idea A o B (o entrambe in sequenza).
Prossimi passi, in ordine:
(a0) FATTO (22 novembre 2026): letti gli output già prodotti.
     - NHN_Z: carico nell'equazione di log sigma_u = +0.416 (SE del modello 0.173, non cluster).
       Confronto soprattutto tra atenei (niente effetti fissi); non concorda con OLS EF (+0.011)
       né con NHN frontiera (−0.084): dipende da dove il modello colloca il carico.
     - Simulazione: OLS e SFA ritrovano i valori veri. A (frontiera, vero 0.12): OLS 0.108,
       NHN 0.118. B (inefficienza, scala vera −0.4, effetto medio vero 0.118): OLS 0.110,
       NHN_Z −0.353. L'OLS trova l'effetto medio ma non distingue il canale; la SFA lo distingue
       solo perché il modello è quello vero e l'assegnazione è casuale.
     - Scatter grezzo: nessuna relazione lineare chiara (forma a campana); punti a gruppi di tre
       quasi fermi (stesso ateneo nei 3 anni); alcuni atenei molto piccoli (log pubblicazioni
       circa 3.5–4) da controllare come outlier nel Blocco 2.
(a) FATTO (22 novembre 2026): g4/08, 09, 10 e loro aggiunta a g4_scripts in run_all_g4.R;
(b) FATTO (22 novembre 2026): g4/11_nhn_start_sensitivity.R (vedi "Diario del percorso");
(c) FATTO (23 novembre 2026): tronco comune del Blocco 2, g4/12 (vedi "Diario del percorso").
(d) FATTO (23 novembre 2026), con la deviazione n. 7. g4/13 robustezze della frontiera: frontiera per anno; costi nominali; docenti + assegnisti;
    senza gli outlier di ap; senza i 3 atenei con output Scopus quasi nullo (Napoli L'Orientale,
    Siena Stranieri, Perugia Stranieri: possibile problema di misura da verificare, perché
    Scopus include anche libri e monografie); solo test.convexity NON .fast con NREP 200
    sotto RUN_SENSITIVITY. test.rts resta .fast (deviazione 7).
(e) FATTO (23 novembre 2026): report/note_for_professor.md. Nota di una pagina per la prof: idea A contro idea B, nostra proposta B, richiesta di dati.
Nota per il report: la forma a campana efficienza-carico (fig_12) è un confronto tra atenei,
non un effetto del carico.

## Verifica di completezza e dubbi aperti (23 novembre 2026)

**Conclusione:** il nucleo empirico comune e gli elementi grafici sono implementati;
il progetto non è ancora pronto per la consegna. Il report è intenzionalmente rinviato.
Il booklet non richiede una stima causale significativa, né di implementare entrambe A e B.

| Requisito del booklet | Stato | Lavoro ancora necessario |
|---|---|---|
| Intervento, confronto, outcome, orizzonte, popolazione | Definiti nella nota e nel DAG | Scriverli nel report; mantenere studenti aggiuntivi a docenti iniziali fissi |
| Metadata, campione, date e mancanti | Tabelle 07, confronto campioni 12 e controlli disponibili | Sintesi nel report; verifiche di fonte elencate sotto |
| DAG | Completato in 16 | Spiegarne le ipotesi e il limite temporale |
| Figura di variazione e tabella dei risultati | Disponibili in 08–13 e 15 | Selezionarle e commentarle nel report/slides |
| Benchmark e diagnostiche OLS/SFA/DEA-FDH | Implementati, con limiti documentati | Esporre equazioni, distribuzione SFA, significato dei punteggi e diagnostiche |
| Identificazione / richiesta dati | Nessuna variazione esogena dimostrata; proposta nella nota | Precisare date, regole di assegnazione, confronto e canali alternativi |
| Simulazione randomizzata | Eseguita dal master, output in template_run | Spiegare perché lì l'interpretazione causale è più forte |
| Report e presentazione | Non prodotti | Report rinviato; formato e durata da concordare, poi slide |

Decisioni che richiedono la prof/gruppo:
1. Basta il tronco comune con discussione della produzione congiunta, oppure aggiungere A o B?
   14 non va avviato finché B non è confermata. Z, campione, stimatore e bandwidth vanno
   resi coerenti; con FDH non si può mantenere automaticamente ESTIMATOR = 3.
2. Tenere i tre atenei umanistici nell'analisi principale (scelta attuale) oppure cambiare
   campione dopo una verifica di copertura? La scelta cambia DEA CRS in FDH.
3. Lunghezza del report, durata e formato della presentazione del 18 dicembre.

Limiti da dichiarare, non motivi automatici per aggiungere altri modelli:
- Causalità: il ritardo annuale e gli effetti fissi non rendono casuale il carico. I costi
  potrebbero essere antecedenti o successivi alla domanda; il DAG assume solo come possibilità
  studenti -> costi. Non presentare le colonne OLS come effetti causali identificati.
- Variazione: il 2.6% è al netto di effetti ateneo e anno, PRIMA degli altri controlli;
  non coincide necessariamente con tutta la variazione residua che identifica il coefficiente.
- SFA: le prove trovano una soluzione verso sigma_v = 0 e instabilità, non dimostrano
  matematicamente l'assenza globale di massimi. NHN_Z agisce sulla scala di inefficienza:
  il suo coefficiente non è direttamente confrontabile con un'elasticità OLS.
- Frontiere: test e subsampling pooled ignorano la dipendenza delle tre osservazioni per
  ateneo; NREP = 200 è una scelta di tempo con un avviso FEAR. Sono limiti da dichiarare.
- La frontiera per anno cambia il riferimento; il miglioramento relativo nel 2023 non
  prova un ritardo di indicizzazione, né distingue uno shock comune da cambiamenti reali.
- Copertura: i metadata definiscono le pubblicazioni come documenti Scopus attribuiti per
  AF-ID. Verificare AF-ID, filtri per tipo di documento e data di estrazione dei tre atenei.
  Scopus include libri e monografie: non si può attribuire automaticamente il basso output
  alla loro esclusione. Fonte verificata il 23 novembre 2026:
  https://www.elsevier.com/products/scopus/content/content-policy-and-selection
- Adjunct 2023: tutti zero è un'anomalia, non una prova documentale di anno mancante.
  Nessuna analisi adjunct è richiesta per chiudere il nucleo del progetto.
- La composizione disciplinare 2018 è una proxy basata su assegnazioni di aree sovrapposte,
  non quote esclusive di pubblicazioni; reputazione e qualità degli studenti non sono misurate.

Prima della consegna:
- Scrivere report e slide; integrare systematic review, simulazione e richiesta dati.
- Preparare eventualmente theory_QA.md per l'orale: previsto nell'handoff, non nel minimo
  del booklet e non ancora realizzato. Non è una nuova analisi richiesta.
- Verificare organizzazione condivisa e divisione dei compiti, ancora non documentate.
- Eseguire il master completo sulla versione definitiva da consegnare; la modalità
  --presentation-only serve solo ad aggiornare la grafica da output già disponibili.

## Card 4 checklist (24 novembre 2026)
Fonte: docs/VQR_Ten_Group_Projects.pdf, p. 5 (card del gruppo 4). Per ogni richiesta: dove è
coperta (script, tabella o figura; tabelle in output/tables/, figure in output/figures/) oppure
"testo da scrivere nel report". "06" indica i file results_group_04_* in output/template_run/.

| Richiesta della card | Dove è coperta | Testo da scrivere nel report |
|---|---|---|
| Domanda causale: un aumento imposto della domanda didattica riduce la ricerca? | Nota alla prof §1; titolo e sottotitolo di fig_16_causal_dag | Sì: domanda, confronto, orizzonte, popolazione (punto 1 dello standard) |
| Intervento (sceglierne uno): più studenti a docenti iniziali fissi, oppure teaching relief | Scelto il primo (CLAUDE.md, Decisioni confermate); fig_16 e table_16_dag_notes; riga "Resources" in table_10_ols_wide (colonne senza costi "not adjusted", con costi "adjusts for prior resources", dal 1/12/2026). Teaching relief solo come alternativa nella richiesta dati (nota §6) | Sì: motivare la scelta e perché il teaching relief è un intervento diverso |
| Variabili: iscritti, docenti interni, costi correnti, pubblicazioni Scopus | 01 (teaching_panel); g4/07: table_sample_flow, table_sample_descriptives, table_missing_values; costi deflazionati in data/ e g4/12; studenti regolari nella colonna (7) di g4/10 | Sì: sezione dati (unità, mancanti, date, deflatore) |
| ADJUNCT FACULTY: 2023 tutto zero, da verificare | g4/07: table_adjunct_check (61/61 zero nel 2023, nessuno zero nel 2020–22); Registro deviazioni n. 5 | Sì: estensione adjunct NON fatta perché il 2023 è di fatto mancante; inserire la verifica della fonte 2023 nella richiesta di dati |
| Misura: lag_log_teaching_load in t−1, outcome log pubblicazioni in t | 05 e 06 del kit; controllo dell'esposizione in g4/07; variazione in g4/08: table_08_ratio_sd, table_08_ratio_by_year, fig_08_ratio_variation, fig_15_variation | Sì: commentare la variazione disponibile (2.6% al netto di effetti ateneo e anno) |
| Fonti diverse del rapporto: calo dei docenti ≠ aumento degli iscritti | g4/09: table_09_decomposition, table_09_change_sources, fig_09_change_sources; frecce "definition" S → L e F → L in fig_16 | Sì: interpretare le quote e il fatto che il rapporto cala soprattutto per la crescita dei docenti |
| Connessione SFA: una frontiera solo ricerca tratta gli obblighi didattici come inefficienza? | 06 (NHN e NHN_Z: results_group_04_sfa_coefficients, results_group_04_sfa_diagnostics); g4/11: table_11_*, fig_11_nhn_starts; g4/12: table_12_*, fig_12_efficiency_vs_load, fig_15_efficiency_vs_load; g4/13: table_13_*, fig_15_robustness | Sì: discussione esplicita. Sì: cosa aggiungerebbe un modello congiunto didattica-ricerca (idea A discussa nella nota §4, non stimata) |
| Disegno causale: regola di iscrizione, allocazione di capacità o teaching relief indipendenti dalle prospettive di ricerca | Nota alla prof §6 (bozza di richiesta dati: numero programmato, date, regole di allocazione) | Sì: richiesta dati e proposta di disegno complete (punto 5 dello standard) |
| Spillover attraverso tasse, finanziamento del personale e composizione degli studenti | Freccia tratteggiata S → C in fig_16 e table_16_dag_edges (dal 1/12/2026 canale residuo: i costi del t−1 precedono in gran parte le iscrizioni dell'a.a. t−1/t); nota §6 (una frase) | Sì: documentare i tre canali prima di affermare la restrizione di esclusione |
| Minacce: reputazione; qualità degli studenti, mix dei programmi e risposte del personale non osservati | Nodi e note del DAG (fig_16, table_16_dag_nodes, table_16_dag_notes); quote disciplinari 2018 come proxy (g4/10, colonne 3–4); effetti fissi di ateneo (colonne 5–7) | Sì: discutere le minacce. Sì: la demografia regionale non soddisfa automaticamente la restrizione di esclusione di uno strumento |
| Compito: scomporre le variazioni del rapporto studenti/docenti | g4/09 (vedi sopra) | Sì: breve commento (vedi riga "Fonti diverse") |
| Compito: risultati con e senza effetti fissi di ateneo | g4/10: table_10_ols_wide, table_10_ols_long; table_15_ols_results | Sì: commento (stima con effetti fissi molto imprecisa: 0.011, SE 0.350) |
| Compito: adjunct come estensione con verifica della fonte 2023 | Non fatta; documentata in g4/07 (table_adjunct_check) | Sì: vedi riga ADJUNCT FACULTY |
