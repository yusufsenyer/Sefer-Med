"use client";

import { useEffect, useMemo, useState } from "react";

const navItems = [
  { id: "discover", label: "Discover" },
  { id: "design", label: "Design" },
  { id: "execute", label: "Execute" },
  { id: "publish", label: "Publish" },
];

const defaultRecentUploads = [
  {
    name: "protocol-v1.2.pdf",
    meta: "2.4 MB - 2 hours ago",
  },
];

const emptyAnalysis = {
  status: "waiting",
  fileName: "",
  datasetExists: null,
  datasetType: "",
  algorithms: [],
  methodologySummary: "",
  dataSource: "",
  note: "",
};

const sampleAnalysis = {
  status: "ready",
  fileName: "protocol-v1.2.pdf",
  datasetExists: true,
  datasetType: "Tablosal klinik veri seti",
  algorithms: ["Random Forest", "XGBoost", "SVM"],
  methodologySummary:
    "Makale, retrospektif kohort tasariminda tablolu klinik veriler ile 30 gunluk MACE sonlanimini inceleyen bir protokol yapisi iceriyor.",
  dataSource: "Makaleden cikarildi",
  note:
    "Discover ciktisi; veri setinin varligini, veri setinin turunu ve makalede adi gecen ML algoritmalarini kullaniciya acik sekilde sunar.",
};

const modelOptions = [
  {
    id: "random-forest",
    name: "Random Forest",
    summary: "Robust ensemble for medical tabular data. Excellent for handling missing values.",
    selected: true,
  },
  {
    id: "xgboost",
    name: "XGBoost",
    summary: "High-performance gradient boosting framework. Optimized for speed and accuracy.",
    selected: true,
  },
  {
    id: "svm",
    name: "SVM",
    summary: "Support Vector Machine. Highly effective in high dimensional feature spaces.",
    selected: false,
  },
  {
    id: "logistic",
    name: "Logistic Reg.",
    summary: "Simple, highly interpretable linear model. Great for baseline performance.",
    selected: false,
  },
  {
    id: "knn",
    name: "KNN",
    summary: "Instance-based non-parametric method. Sensitive to local data structure.",
    selected: false,
  },
  {
    id: "neural-network",
    name: "Neural Network",
    summary: "Multi-layer perceptron architecture. Best for highly complex nonlinear patterns.",
    selected: false,
  },
];

const metricRows = [
  { label: "Accuracy", value: "0.86", tone: "good" },
  { label: "F1 Score", value: "0.79", tone: "good" },
  { label: "ROC AUC", value: "0.83", tone: "good" },
  { label: "Sensitivity", value: "0.72", tone: "warn" },
];

export default function SeferMedApp() {
  const [activeStage, setActiveStage] = useState("discover");
  const [fileName, setFileName] = useState("");
  const [analysis, setAnalysis] = useState(emptyAnalysis);
  const [assistantInput, setAssistantInput] = useState("");
  const [assistantLog, setAssistantLog] = useState([]);
  const [selectedModels, setSelectedModels] = useState(
    modelOptions.filter((model) => model.selected).map((model) => model.id),
  );
  const [optimizationGoal, setOptimizationGoal] = useState("Accuracy");
  const [validationMode, setValidationMode] = useState("K-Fold");
  const [useControlGroup, setUseControlGroup] = useState(true);
  const [useSmote, setUseSmote] = useState(false);

  const recentUploads = useMemo(() => {
    if (!fileName) return defaultRecentUploads;

    return [
      {
        name: fileName,
        meta: "Ready for Discover analysis",
      },
      ...defaultRecentUploads,
    ];
  }, [fileName]);

  const selectedModelNames = useMemo(
    () =>
      modelOptions
        .filter((model) => selectedModels.includes(model.id))
        .map((model) => model.name),
    [selectedModels],
  );

  function handleFileChange(event) {
    const file = event.target.files?.[0];
    if (!file) return;

    setFileName(file.name);
    setAnalysis({
      ...emptyAnalysis,
      fileName: file.name,
      status: "uploaded",
    });
  }

  function applyAnalysisResult(payload) {
    setAnalysis({
      status: payload?.status ?? "ready",
      fileName: payload?.fileName ?? fileName,
      datasetExists:
        typeof payload?.datasetExists === "boolean" ? payload.datasetExists : null,
      datasetType: payload?.datasetType ?? "",
      algorithms: Array.isArray(payload?.algorithms) ? payload.algorithms : [],
      methodologySummary: payload?.methodologySummary ?? "",
      dataSource: payload?.dataSource ?? "",
      note: payload?.note ?? "",
    });
  }

  function runDemoAnalysis() {
    if (!fileName) return;
    applyAnalysisResult({ ...sampleAnalysis, fileName });
  }

  function toggleModel(modelId) {
    setSelectedModels((current) => {
      if (current.includes(modelId)) {
        return current.length === 1 ? current : current.filter((id) => id !== modelId);
      }

      return [...current, modelId];
    });
  }

  function addAssistantPrompt(text) {
    setAssistantInput(text);
    setAssistantLog((current) => [...current, text]);
  }

  function sendAssistantMessage() {
    const value = assistantInput.trim();
    if (!value) return;
    setAssistantLog((current) => [...current, value]);
    setAssistantInput("");
  }

  useEffect(() => {
    window.seferMedDiscoverUI = {
      applyAnalysisResult,
      resetAnalysis: () =>
        setAnalysis((current) => ({
          ...emptyAnalysis,
          fileName: current.fileName || fileName,
          status: fileName ? "uploaded" : "waiting",
        })),
      getAnalysisResult: () => analysis,
    };

    window.seferMedWorkflowUI = {
      setStage: setActiveStage,
      getStage: () => activeStage,
      getDesignConfiguration: () => ({
        models: selectedModelNames,
        optimizationGoal,
        validationMode,
        useControlGroup,
        useSmote,
      }),
    };

    return () => {
      delete window.seferMedDiscoverUI;
      delete window.seferMedWorkflowUI;
    };
  }, [
    activeStage,
    analysis,
    fileName,
    optimizationGoal,
    selectedModelNames,
    useControlGroup,
    useSmote,
    validationMode,
  ]);

  return (
    <div className="discover-app">
      <aside className="sidebar">
        <div className="brand">
          <div className="brand-badge">{plusIcon()}</div>
          <div className="brand-title">Sefer-Med</div>
        </div>

        <div className="nav-heading">
          <strong>Navigation</strong>
          <span>ML Workflow</span>
        </div>

        <nav className="nav-list" aria-label="Workflow">
          {navItems.map((item) => (
            <button
              key={item.id}
              type="button"
              className={`nav-item ${activeStage === item.id ? "active" : ""}`}
              aria-current={activeStage === item.id ? "page" : undefined}
              onClick={() => setActiveStage(item.id)}
            >
              <span className="nav-icon">
                {item.id === "discover" && searchIcon()}
                {item.id === "design" && beakerIcon()}
                {item.id === "execute" && playIcon()}
                {item.id === "publish" && publishIcon()}
              </span>
              <span>{item.label}</span>
            </button>
          ))}
        </nav>
      </aside>

      <div className="main-shell">
        <header className="topbar">
          <label className="searchbar">
            <span className="toolbar-icon">{searchIcon()}</span>
            <input type="text" placeholder="Search parameters or models..." />
          </label>

          <div className="topbar-actions">
            <button type="button" className="icon-button" aria-label="Notifications">
              {bellIcon()}
            </button>
            <button type="button" className="icon-button" aria-label="User profile">
              {userIcon()}
            </button>
          </div>
        </header>

        {activeStage === "discover" && (
          <DiscoverScreen
            fileName={fileName}
            analysis={analysis}
            recentUploads={recentUploads}
            handleFileChange={handleFileChange}
            runDemoAnalysis={runDemoAnalysis}
            addAssistantPrompt={addAssistantPrompt}
            assistantInput={assistantInput}
            setAssistantInput={setAssistantInput}
            sendAssistantMessage={sendAssistantMessage}
            assistantLog={assistantLog}
          />
        )}

        {activeStage === "design" && (
          <DesignScreen
            analysis={analysis}
            selectedModels={selectedModels}
            selectedModelNames={selectedModelNames}
            optimizationGoal={optimizationGoal}
            validationMode={validationMode}
            useControlGroup={useControlGroup}
            useSmote={useSmote}
            setOptimizationGoal={setOptimizationGoal}
            setValidationMode={setValidationMode}
            setUseControlGroup={setUseControlGroup}
            setUseSmote={setUseSmote}
            toggleModel={toggleModel}
            goExecute={() => setActiveStage("execute")}
          />
        )}

        {activeStage === "execute" && (
          <ExecuteScreen
            selectedModelNames={selectedModelNames}
            optimizationGoal={optimizationGoal}
            validationMode={validationMode}
            useControlGroup={useControlGroup}
            useSmote={useSmote}
            goPublish={() => setActiveStage("publish")}
          />
        )}

        {activeStage === "publish" && (
          <PublishScreen
            selectedModelNames={selectedModelNames}
            analysis={analysis}
            optimizationGoal={optimizationGoal}
            validationMode={validationMode}
          />
        )}
      </div>
    </div>
  );
}

function DiscoverScreen({
  fileName,
  analysis,
  recentUploads,
  handleFileChange,
  runDemoAnalysis,
  addAssistantPrompt,
  assistantInput,
  setAssistantInput,
  sendAssistantMessage,
  assistantLog,
}) {
  return (
    <main className="page-grid">
      <section className="content-column">
        <header className="page-header">
          <h1>Upload Protocol</h1>
          <p>
            Begin the discovery phase by uploading your initial protocol document.
            Today&apos;s scope is limited to the Discover interface and the article analysis summary.
          </p>
        </header>

        <section className="upload-card">
          <div className="dropzone">
            <div className="dropzone-inner">
              <div className="cloud-mark">{cloudIcon()}</div>
              <h2>Drag &amp; Drop Zone</h2>
              <p>
                Upload your PDF, DOCX, or plain text protocol files here.
                <br />
                Files will be securely processed and prepared for Discover analysis.
              </p>

              <label className="file-button">
                <input type="file" accept=".pdf,.doc,.docx,.txt" onChange={handleFileChange} />
                <span>{folderIcon()}</span>
                <span>Select File</span>
              </label>

              {fileName && <div className="selected-file">{fileName}</div>}
            </div>
          </div>

          <div className="upload-footer">
            <div className="format-list">
              <span>{fileIcon()} PDF</span>
              <span>{fileIcon()} DOCX</span>
              <span>{fileIcon()} TXT</span>
            </div>
            <span className="max-size">Max size: 50MB</span>
          </div>
        </section>

        <ArticleAnalysis analysis={analysis} runDemoAnalysis={runDemoAnalysis} fileName={fileName} />
      </section>

      <aside className="side-column">
        <HowItWorksCard />
        <RecentUploadsCard recentUploads={recentUploads} />
        <CoPilotCard
          addAssistantPrompt={addAssistantPrompt}
          assistantInput={assistantInput}
          setAssistantInput={setAssistantInput}
          sendAssistantMessage={sendAssistantMessage}
          assistantLog={assistantLog}
        />
      </aside>
    </main>
  );
}

function ArticleAnalysis({ analysis, runDemoAnalysis, fileName }) {
  return (
    <section className="analysis-card">
      <div className="analysis-head">
        <div>
          <h2>Makale Analizi</h2>
          <p>
            Discover asamasinda bugun cikarilacak bilgiler: veri seti var mi,
            varsa turu ne ve makalede hangi ML algoritmalari kullanilmis.
          </p>
        </div>
        <button
          type="button"
          className="analyze-button"
          onClick={runDemoAnalysis}
          disabled={!fileName}
        >
          Belgeyi Analiz Et
        </button>
      </div>

      <div className="analysis-grid">
        <article className="analysis-item">
          <small>Veri seti var mi?</small>
          <strong>
            {analysis.datasetExists === null
              ? "Analiz bekleniyor"
              : analysis.datasetExists
                ? "Evet"
                : "Hayir"}
          </strong>
          <p>Makalede ham veri seti veya orneklem tablosu bulunup bulunmadigi bu alanda gosterilir.</p>
        </article>

        <article className="analysis-item">
          <small>Veri seti turu</small>
          <strong>{analysis.datasetType || "Henuz belirlenmedi"}</strong>
          <p>Veri seti varsa turu kullaniciya acik sekilde gosterilir.</p>
        </article>

        <article className="analysis-item">
          <small>Kullanilan ML algoritmalari</small>
          <strong>
            {analysis.algorithms.length > 0
              ? analysis.algorithms.join(", ")
              : "Henuz belirlenmedi"}
          </strong>
          <p>Makalede adi gecen makine ogrenmesi algoritmalari burada listelenir.</p>
        </article>
      </div>

      <div className="analysis-note">
        <strong>Discover Ozeti</strong>
        <p>
          {analysis.note ||
            "Sistem sonucu window.seferMedDiscoverUI.applyAnalysisResult(...) ile bu arayuze basabilir."}
        </p>
      </div>

      <div className="analysis-meta-grid">
        <article className="meta-card">
          <small>Metodoloji Ozeti</small>
          <strong>{analysis.methodologySummary || "Henuz gelmedi"}</strong>
        </article>
        <article className="meta-card">
          <small>Veri Kaynagi</small>
          <strong>{analysis.dataSource || "Henuz gelmedi"}</strong>
        </article>
        <article className="meta-card">
          <small>Durum</small>
          <strong>{mapStatusLabel(analysis.status)}</strong>
        </article>
      </div>
    </section>
  );
}

function DesignScreen({
  analysis,
  selectedModels,
  selectedModelNames,
  optimizationGoal,
  validationMode,
  useControlGroup,
  useSmote,
  setOptimizationGoal,
  setValidationMode,
  setUseControlGroup,
  setUseSmote,
  toggleModel,
  goExecute,
}) {
  return (
    <main className="workflow-page">
      <header className="page-header workflow-header">
        <div>
          <h1>Model Configuration Cockpit</h1>
          <p>Refine your machine learning stack and parameters for the current cohort.</p>
        </div>
      </header>

      <section className="config-bar">
        <div className="config-title">
          <span className="config-icon">{slidersIcon()}</span>
          <div>
            <strong>Global Parameters</strong>
            <p>Configure baseline settings</p>
          </div>
        </div>

        <SegmentedControl
          title="Optimization Goal"
          options={["Accuracy", "Speed", "Balanced"]}
          value={optimizationGoal}
          onChange={setOptimizationGoal}
        />

        <SegmentedControl
          title="Validation"
          options={["K-Fold", "Holdout"]}
          value={validationMode}
          onChange={setValidationMode}
        />

        <div className="toggle-group">
          <Toggle label="Control Group" checked={useControlGroup} onChange={setUseControlGroup} />
          <Toggle label="SMOTE" checked={useSmote} onChange={setUseSmote} />
        </div>
      </section>

      <section className="workflow-section">
        <div className="section-heading">
          <h2>Candidate Models</h2>
          <span>{modelOptions.length} Available</span>
        </div>

        <div className="model-grid">
          {modelOptions.map((model) => {
            const isSelected = selectedModels.includes(model.id);
            return (
              <button
                type="button"
                key={model.id}
                className={`model-card ${isSelected ? "selected" : ""}`}
                onClick={() => toggleModel(model.id)}
              >
                <span className="model-icon">{modelIcon(model.id)}</span>
                <span className="model-copy">
                  <strong>{model.name}</strong>
                  <small>{model.summary}</small>
                </span>
                {isSelected && <span className="selected-check">{checkIcon()}</span>}
              </button>
            );
          })}
        </div>
      </section>

      <section className="bottom-action-bar">
        <div className="status-pill">
          <span className="status-dot" />
          <span>System Ready</span>
        </div>

        <div className="action-summary">
          <span>{selectedModelNames.join(", ")}</span>
          <button type="button" className="primary-action" onClick={goExecute}>
            {rocketIcon()}
            Execute Training
          </button>
        </div>
      </section>

      <aside className="workflow-assist">
        <StageAdvisorCard
          title="AI Co-Pilot"
          badge="Design"
          body={`Discover indicates ${analysis.datasetType || "tabular clinical variables"}; Random Forest and XGBoost are suitable first-pass candidates.`}
          items={[
            "Use interpretable baseline before complex models.",
            "Keep K-Fold validation for small clinical cohorts.",
            "Enable SMOTE only when class imbalance is confirmed.",
          ]}
        />
      </aside>
    </main>
  );
}

function ExecuteScreen({
  selectedModelNames,
  optimizationGoal,
  validationMode,
  useControlGroup,
  useSmote,
  goPublish,
}) {
  return (
    <main className="workflow-page execute-layout">
      <header className="page-header workflow-header">
        <div>
          <h1>Training and Result Lab</h1>
          <p>Simulate model training, inspect performance metrics, and review clinical validity.</p>
        </div>
        <span className="run-badge">Running: {selectedModelNames[0] || "Random Forest"}</span>
      </header>

      <section className="pipeline-card">
        <div className="pipeline-step complete">
          <span>{checkIcon()}</span>
          <strong>Preprocess</strong>
          <small>complete</small>
        </div>
        <div className="pipeline-line" />
        <div className="pipeline-step complete">
          <span>{checkIcon()}</span>
          <strong>Train</strong>
          <small>complete</small>
        </div>
        <div className="pipeline-line active" />
        <div className="pipeline-step active">
          <span>75%</span>
          <strong>Validate</strong>
          <small>running</small>
        </div>
        <div className="pipeline-line" />
        <div className="pipeline-step">
          <span>{hourglassIcon()}</span>
          <strong>Calibrate</strong>
          <small>waiting</small>
        </div>
      </section>

      <section className="execute-grid">
        <article className="chart-card">
          <h2>Learning Curve</h2>
          <div className="line-chart" aria-label="Learning curve preview">
            <span className="chart-line train" />
            <span className="chart-line valid" />
            <span className="early-stop" />
          </div>
          <div className="chart-legend">
            <span><i className="legend-dot train" />Training loss</span>
            <span><i className="legend-dot valid" />Validation loss</span>
          </div>
        </article>

        <article className="chart-card">
          <h2>ROC Curve</h2>
          <div className="roc-chart" aria-label="ROC curve preview">
            <span className="roc-diagonal" />
            <span className="roc-line" />
            <strong>AUC 0.83</strong>
          </div>
        </article>

        <article className="metrics-card">
          <h2>Performance Metrics</h2>
          <div className="metric-list">
            {metricRows.map((metric) => (
              <div className="metric-row" key={metric.label}>
                <span>{metric.label}</span>
                <strong className={metric.tone}>{metric.value}</strong>
              </div>
            ))}
          </div>
        </article>

        <article className="matrix-card">
          <h2>Confusion Matrix</h2>
          <div className="matrix-grid">
            <span />
            <strong>Predicted +</strong>
            <strong>Predicted -</strong>
            <strong>Actual +</strong>
            <b>42 TP</b>
            <b>11 FN</b>
            <strong>Actual -</strong>
            <b>9 FP</b>
            <b>138 TN</b>
          </div>
        </article>
      </section>

      <section className="clinical-card">
        <div>
          <h2>Clinical Validity Check</h2>
          <p>
            Sensitivity is acceptable for prototype review, but clinical deployment would require
            stronger external validation and calibration reporting.
          </p>
        </div>
        <div className="clinical-list">
          <span>{validationMode} validation active</span>
          <span>{useControlGroup ? "Control group enabled" : "Control group disabled"}</span>
          <span>{useSmote ? "SMOTE enabled" : "SMOTE disabled"}</span>
          <span>Optimization: {optimizationGoal}</span>
        </div>
      </section>

      <section className="bottom-action-bar">
        <div className="status-pill">
          <span className="status-dot" />
          <span>Training Simulation Ready</span>
        </div>
        <button type="button" className="primary-action" onClick={goPublish}>
          {publishIcon()}
          Prepare Publication Draft
        </button>
      </section>

      <aside className="workflow-assist">
        <StageAdvisorCard
          title="AI Co-Pilot"
          badge="Execute"
          body="Metrics are interpreted in clinical context, not only as raw model scores."
          items={[
            "Low sensitivity may miss clinically important positive cases.",
            "ROC AUC should be reported with validation method.",
            "Calibration should be completed before final reporting.",
          ]}
        />
      </aside>
    </main>
  );
}

function PublishScreen({ selectedModelNames, analysis, optimizationGoal, validationMode }) {
  return (
    <main className="workflow-page publish-layout">
      <header className="page-header workflow-header">
        <div>
          <h1>Publication Draft Builder</h1>
          <p>Convert findings, model performance, and figures into an academic report draft.</p>
        </div>
        <button type="button" className="secondary-action">
          {calendarIcon()}
          Today
        </button>
      </header>

      <section className="report-preview">
        <div className="report-toolbar">
          <strong>JAMA-style Draft Preview</strong>
          <span>Editable manuscript sections</span>
        </div>
        <article className="paper">
          <h2>Methods</h2>
          <p>
            This prototype evaluates a machine learning workflow using a structured protocol
            document and a {analysis.datasetType || "clinical tabular dataset"} prepared during
            the Discover phase.
          </p>
          <p>
            Candidate models included {selectedModelNames.join(", ") || "Random Forest and XGBoost"}.
            The optimization target was {optimizationGoal.toLowerCase()} and validation was performed
            with {validationMode}.
          </p>
          <h2>Results</h2>
          <p>
            The best simulated model reached ROC AUC 0.83 with balanced accuracy and F1 behavior
            suitable for MVP review. Confusion matrix and ROC figures are attached from Execute.
          </p>
        </article>
      </section>

      <section className="publish-grid">
        <article className="checklist-card">
          <h2>Export Checklist</h2>
          <div className="checklist">
            <span>{checkIcon()} Methods section generated</span>
            <span>{checkIcon()} Metrics inserted</span>
            <span>{checkIcon()} ROC and confusion matrix referenced</span>
            <span>{alertIcon()} Calibration paragraph needs review</span>
          </div>
        </article>

        <article className="transparency-card">
          <h2>AI Use Transparency</h2>
          <div className="two-column-list">
            <div>
              <strong>Used</strong>
              <span>{checkIcon()} Model comparison</span>
              <span>{checkIcon()} Report draft</span>
              <span>{checkIcon()} Citation prompts</span>
            </div>
            <div>
              <strong>Not Used</strong>
              <span>{xIcon()} Final clinical decision</span>
              <span>{xIcon()} Manual interpretation</span>
              <span>{xIcon()} Unverified citation insertion</span>
            </div>
          </div>
        </article>
      </section>

      <section className="bottom-action-bar">
        <div className="status-pill">
          <span className="status-dot" />
          <span>Draft Ready for Review</span>
        </div>
        <button type="button" className="primary-action">
          {fileIcon()}
          Export .docx
        </button>
      </section>

      <aside className="workflow-assist">
        <StageAdvisorCard
          title="AI Co-Pilot"
          badge="Publish"
          body="Draft language is prepared for academic review, while final responsibility remains with the researcher."
          items={[
            "Keep unverified citations out of the final draft.",
            "Report dataset source clearly.",
            "Attach model metrics and figures as appendix material.",
          ]}
        />
      </aside>
    </main>
  );
}

function SegmentedControl({ title, options, value, onChange }) {
  return (
    <div className="segmented-block">
      <strong>{title}</strong>
      <div className="segmented-control">
        {options.map((option) => (
          <button
            type="button"
            key={option}
            className={value === option ? "active" : ""}
            onClick={() => onChange(option)}
          >
            {option}
          </button>
        ))}
      </div>
    </div>
  );
}

function Toggle({ label, checked, onChange }) {
  return (
    <label className="switch-wrap">
      <span>{label}</span>
      <button
        type="button"
        className={`switch ${checked ? "on" : ""}`}
        onClick={() => onChange(!checked)}
        aria-pressed={checked}
        aria-label={label}
      >
        <i />
      </button>
    </label>
  );
}

function StageAdvisorCard({ title, badge, body, items }) {
  return (
    <section className="advisor-card">
      <div className="advisor-head">
        <span className="brand-badge small">{plusIcon()}</span>
        <div>
          <h2>{title}</h2>
          <small>{badge} guidance</small>
        </div>
      </div>
      <p>{body}</p>
      <div className="advisor-list">
        {items.map((item) => (
          <span key={item}>{checkIcon()} {item}</span>
        ))}
      </div>
    </section>
  );
}

function HowItWorksCard() {
  return (
    <section className="panel-card">
      <div className="panel-head">
        <span className="info-icon">{infoIcon()}</span>
        <h3>How It Works</h3>
      </div>

      <ol className="step-list">
        <li>
          <span className="step-badge active">1</span>
          <div>
            <strong>Upload</strong>
            <p>Submit the article or protocol document to the system.</p>
          </div>
        </li>
        <li>
          <span className="step-badge">2</span>
          <div>
            <strong>Analyze</strong>
            <p>AI extracts dataset presence, dataset type, and mentioned ML algorithms.</p>
          </div>
        </li>
        <li>
          <span className="step-badge">3</span>
          <div>
            <strong>Review</strong>
            <p>Verify Discover findings and prepare for the next phase.</p>
          </div>
        </li>
      </ol>

      <button type="button" className="learn-link">
        Learn more about analysis
        <span>{">"}</span>
      </button>
    </section>
  );
}

function RecentUploadsCard({ recentUploads }) {
  return (
    <section className="panel-card">
      <div className="panel-head">
        <h3>Recent Uploads</h3>
      </div>

      <div className="recent-list">
        {recentUploads.map((item) => (
          <article key={`${item.name}-${item.meta}`} className="recent-item">
            <div className="recent-file-icon">{fileCardIcon()}</div>
            <div>
              <strong>{item.name}</strong>
              <p>{item.meta}</p>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}

function CoPilotCard({
  addAssistantPrompt,
  assistantInput,
  setAssistantInput,
  sendAssistantMessage,
  assistantLog,
}) {
  return (
    <section className="copilot-card">
      <div className="copilot-head">
        <div className="copilot-title">
          <span className="copilot-dot" />
          <strong>AI Co-Pilot</strong>
        </div>
        <button type="button" className="collapse-button" aria-label="Collapse">
          ^
        </button>
      </div>

      <div className="copilot-body">
        <p>
          I&apos;m ready to analyze your protocol. Once the file is uploaded, I can help interpret
          the Discover output.
        </p>

        <div className="copilot-actions">
          <button
            type="button"
            className="small-button"
            onClick={() => addAssistantPrompt("What can you extract?")}
          >
            What can you extract?
          </button>
          <button
            type="button"
            className="small-button"
            onClick={() => addAssistantPrompt("Show sample Discover output")}
          >
            Show examples
          </button>
        </div>

        <div className="assistant-compose">
          <input
            type="text"
            placeholder="Ask the Co-Pilot"
            value={assistantInput}
            onChange={(event) => setAssistantInput(event.target.value)}
            onKeyDown={(event) => {
              if (event.key === "Enter") {
                sendAssistantMessage();
              }
            }}
          />
          <button
            type="button"
            className="icon-button small"
            onClick={sendAssistantMessage}
            aria-label="Send"
          >
            {sendIcon()}
          </button>
        </div>

        {assistantLog.length > 0 && (
          <div className="assistant-log">
            {assistantLog.slice(-3).map((item, index) => (
              <div key={`${item}-${index}`} className="assistant-log-item">
                {item}
              </div>
            ))}
          </div>
        )}
      </div>
    </section>
  );
}

function mapStatusLabel(status) {
  if (status === "ready") return "Analiz tamamlandi";
  if (status === "uploaded") return "Dosya yuklendi";
  return "Bekleniyor";
}

function plusIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M12 7v10" />
      <path d="M7 12h10" />
    </svg>
  );
}

function searchIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="11" cy="11" r="7" />
      <path d="M20 20l-4.2-4.2" />
    </svg>
  );
}

function beakerIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M10 3h4" />
      <path d="M10 3v6l-4.5 8.2A2 2 0 0 0 7.3 20h9.4a2 2 0 0 0 1.8-2.8L14 9V3" />
    </svg>
  );
}

function playIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="12" cy="12" r="9" />
      <path d="M10 8l6 4-6 4z" />
    </svg>
  );
}

function publishIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M12 17V7" />
      <path d="M8.5 10.5L12 7l3.5 3.5" />
      <path d="M5 19h14" />
    </svg>
  );
}

function bellIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M15 18H5.8a1 1 0 0 1-.8-1.6L7 13.5V10a5 5 0 0 1 10 0v3.5l2 2.9a1 1 0 0 1-.8 1.6H15" />
      <path d="M10 20a2 2 0 0 0 4 0" />
    </svg>
  );
}

function userIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="12" cy="8" r="4" />
      <path d="M4 21a8 8 0 0 1 16 0" />
    </svg>
  );
}

function cloudIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M7 18a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1.2A4 4 0 1 1 17 18H7z" />
      <path d="M12 10v6" />
      <path d="M9.5 12.5L12 10l2.5 2.5" />
    </svg>
  );
}

function folderIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M3 7h5l2 2h11v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7z" />
    </svg>
  );
}

function fileIcon() {
  return (
    <svg viewBox="0 0 24 24" className="tiny-icon" aria-hidden="true">
      <path d="M7 3h7l4 4v14H7z" />
      <path d="M14 3v5h5" />
    </svg>
  );
}

function infoIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="12" cy="12" r="9" />
      <path d="M12 10v6" />
      <path d="M12 7h.01" />
    </svg>
  );
}

function fileCardIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M7 3h7l4 4v14H7z" />
      <path d="M14 3v5h5" />
      <path d="M10 12h4" />
      <path d="M10 16h4" />
    </svg>
  );
}

function sendIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M4 12l15-7-4 7 4 7-15-7z" />
    </svg>
  );
}

function slidersIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M5 8h14" />
      <path d="M5 16h14" />
      <path d="M9 5v6" />
      <path d="M15 13v6" />
    </svg>
  );
}

function modelIcon(id) {
  if (id === "random-forest") return treeIcon();
  if (id === "xgboost") return nodesIcon();
  if (id === "svm") return dotsIcon();
  if (id === "logistic") return trendIcon();
  if (id === "knn") return clusterIcon();
  return networkIcon();
}

function treeIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M12 4v16" />
      <path d="M8 8l4-4 4 4" />
      <path d="M7 14l5-5 5 5" />
    </svg>
  );
}

function nodesIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="12" cy="5" r="2" />
      <circle cx="6" cy="18" r="2" />
      <circle cx="18" cy="18" r="2" />
      <path d="M12 7v4l-6 5" />
      <path d="M12 11l6 5" />
    </svg>
  );
}

function dotsIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="7" cy="8" r="2" />
      <circle cx="17" cy="8" r="2" />
      <circle cx="12" cy="16" r="2" />
    </svg>
  );
}

function trendIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M5 16l5-5 3 3 6-7" />
    </svg>
  );
}

function clusterIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="8" cy="8" r="2" />
      <circle cx="15" cy="7" r="2" />
      <circle cx="16" cy="16" r="2" />
      <circle cx="7" cy="15" r="2" />
    </svg>
  );
}

function networkIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <circle cx="6" cy="12" r="2" />
      <circle cx="18" cy="6" r="2" />
      <circle cx="18" cy="18" r="2" />
      <path d="M8 11l8-4" />
      <path d="M8 13l8 4" />
    </svg>
  );
}

function checkIcon() {
  return (
    <svg viewBox="0 0 24 24" className="tiny-icon" aria-hidden="true">
      <path d="M5 12l4 4L19 6" />
    </svg>
  );
}

function xIcon() {
  return (
    <svg viewBox="0 0 24 24" className="tiny-icon" aria-hidden="true">
      <path d="M6 6l12 12" />
      <path d="M18 6L6 18" />
    </svg>
  );
}

function alertIcon() {
  return (
    <svg viewBox="0 0 24 24" className="tiny-icon" aria-hidden="true">
      <path d="M12 8v5" />
      <path d="M12 17h.01" />
      <path d="M10.3 4.5L2.8 18a2 2 0 0 0 1.7 3h15a2 2 0 0 0 1.7-3L13.7 4.5a2 2 0 0 0-3.4 0z" />
    </svg>
  );
}

function rocketIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M5 19c2.5-.5 4.5-1.6 6-3.4" />
      <path d="M14 4c3.5-.5 5.5.1 6 1 .9 1.5-1 6.7-5.4 11.1L9 10.5C10.8 7.4 12.5 4.9 14 4z" />
      <path d="M8 14l2 2" />
    </svg>
  );
}

function hourglassIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M7 3h10" />
      <path d="M7 21h10" />
      <path d="M8 3c0 5 8 5 8 9s-8 4-8 9" />
      <path d="M16 3c0 5-8 5-8 9s8 4 8 9" />
    </svg>
  );
}

function calendarIcon() {
  return (
    <svg viewBox="0 0 24 24" className="icon" aria-hidden="true">
      <path d="M7 3v4" />
      <path d="M17 3v4" />
      <path d="M4 8h16" />
      <path d="M5 5h14v16H5z" />
    </svg>
  );
}
