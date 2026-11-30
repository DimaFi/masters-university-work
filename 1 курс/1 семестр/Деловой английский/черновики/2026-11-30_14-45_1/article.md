# AnomalyNet: Cascaded Intrusion Detection for Heterogeneous Networks

## Abstract

Intrusion detection in heterogeneous networks requires both reliable attack screening and an interpretable description of suspicious traffic. This paper presents AnomalyNet, a prototype that combines binary detection with subsequent attack classification and separate model pipelines for Internet of Things and general network traffic. The implementation uses CatBoost classifiers, fixed feature schemas and a web interface for selecting detection presets. Results reported in the underlying bachelor's thesis show a binary F1 score of 0.9941 on its IoT test partition, while multiclass performance and false alarms expose important limitations. The study highlights threshold selection, class coverage and domain shift as essential considerations when translating offline model results into operational monitoring.

**Keywords:** intrusion detection; network traffic; machine learning; CatBoost; cascaded classification; Internet of Things; domain shift.

## 1 Introduction

A network containing IoT devices, workstations and servers produces several types of legitimate behaviour. A model trained on one traffic distribution may therefore generate misleading alerts on another. A practical intrusion detection system must distinguish the question of whether a flow is suspicious from the question of which attack category best describes it. These decisions also need to remain understandable to the person investigating an alert.

AnomalyNet was developed as a bachelor's research project at Saratov State University [1]. Its contribution is an integrated prototype with cascaded classifiers, separate IoT and general network pipelines, and an operator interface. The research question addressed here is how this architecture supports traffic analysis and what the reported experiments establish about its limitations. The work concerns supervised recognition of labelled traffic patterns; it does not establish general detection of previously unseen attacks.

## 2 Materials and Methods

### 2.1 Data and preprocessing

The thesis uses the flow-based part of CIC IoT-DIAD 2024 for its initial IoT detector [2]. CICIoT2023 supplies the alternative IoT multiclass model [3]. CICIDS2017 supports the general network branch [4], while CICIDS2017 and CSE-CIC-IDS2018 also provide additional training examples for the initial IoT multiclass classifier. These sources serve different purposes and are not treated as a single interchangeable benchmark.

The implementation describes a 71-feature schema for the initial IoT and general network models and a separate 46-feature schema for the advanced IoT classifier. Features represent flow statistics, including packet sizes, inter-arrival times and TCP flags. Their names and order are stored with each model. Non-finite values are converted to missing values, and replacement medians are fitted on training data before application to validation and test partitions [1]. The precise mapping from each original dataset export to these retained schemas remains necessary for independent reproduction.

For the principal IoT experiment, source CSV files were allocated to separate partitions. Classes represented by a single source file, including BruteForce and Recon in the described export, were assigned only to training. This reduces one source of overlap but limits evaluation of those classes. The balanced binary training set contains 549,818 records. The test partition contains 3,974,922 records, including 38,895 benign flows and 3,936,027 attack flows. This attack-heavy composition describes the experimental partition, rather than an assumed operational attack prevalence [1].

### 2.2 Cascaded detection and implementation

CatBoost provides the supervised classifiers. Its original formulation introduces ordered boosting to address a form of prediction shift during training [5]. In AnomalyNet, the first decision is binary: benign or suspicious. A flow that passes the suspicion threshold can then receive a multiclass attack label. Separating these decisions allows an alert to be retained when the subsequent classifier cannot assign a reliable category.

The Simple preset combines the initial IoT binary model with the 71-feature multiclass model. Advanced combines the initial detector with the 46-feature IoT classifier. The general network pipeline has its own binary and multiclass models. An Auto mode selects a pipeline using device information from the network map [1]. The five component models are therefore alternatives within a configurable architecture, rather than five sequential tests applied to every flow.

The prototype captures packets with Scapy, aggregates them into flows and exposes events through a FastAPI service and a React interface. DNS and TLS monitoring provide supplementary observations. Their presence does not by itself demonstrate reliable identification of every infrastructure attack. Figure 1 shows the existing preset selector, which makes the choice between model pipelines visible to the operator.

![Figure 1. Model preset selection in the AnomalyNet interface. Original screenshot supplied with the thesis materials; Russian labels are retained. The screen documents available controls, not measured detection accuracy.](figures/presets-original.jpg)

## 3 Results and Discussion

### 3.1 Reported component results

Table 1 summarises model-level results from the thesis [1]. Binary F1 and macro F1 describe different prediction tasks. Moreover, the IoT classifiers use different datasets and feature spaces. Their values cannot establish a controlled improvement caused solely by replacing one cascade stage.

Table 1. Component results reported in the thesis; evaluation settings differ between rows.

| Component | Evaluation data | Reported metric |
| --- | --- | --- |
| IoT binary (Stage1) | IoT-DIAD 2024 | F1 = 0.9941; ROC-AUC = 0.9963 |
| IoT multiclass (Stage2) | IoT-DIAD 2024 | Macro F1 = 0.3084 |
| Advanced IoT (Stage3) | CICIoT2023 | Macro F1 = 0.8192 |
| General binary | CICIDS2017 | F1 = 0.9984; FPR = 0.08% |
| General multiclass | CICIDS2017 | Macro F1 = 0.9777 |

The initial multiclass model illustrates why aggregate accuracy is insufficient: its reported accuracy is 0.9519, but macro F1 is 0.3084. Strong performance on frequent labels can coexist with weak recognition of less represented classes. Class-specific support and the treatment of absent test classes must therefore accompany a publication-quality evaluation.

### 3.2 Thresholds and false alarms

At the selected IoT binary threshold of 0.70, the thesis reports 1,299 false positives among 38,895 benign test flows. The resulting false-positive rate is approximately 3.34%. Table 2 uses the same benign denominator for all listed thresholds. Although attack precision is close to one on this partition, attacks account for approximately 99% of its records. High attack-positive scores therefore do not remove the need to examine benign false alarms.

Table 2. Threshold trade-off on the thesis IoT test partition; FPR is recalculated from the reported benign counts.

| Threshold | Attack recall | False positives | Benign FPR |
| --- | --- | --- | --- |
| 0.25 | 0.9961 | 13,379 | 34.40% |
| 0.50 | 0.9923 | 3,158 | 8.12% |
| 0.70 | 0.9887 | 1,299 | 3.34% |
| 0.90 | 0.9850 | 412 | 1.06% |

Raising the threshold reduces false alerts while also losing some attacks. The operational choice consequently depends on representative benign traffic and the cost of missed detections. A threshold selected on a validation partition should be fixed before final testing; an independent operational dataset is needed to establish its suitability outside the laboratory.

### 3.3 Deployment observations and limitations

The thesis also describes controlled VPS and virtual-machine demonstrations. Flood traffic produced alerts, but SSH brute-force traffic could be labelled Recon, and short legitimate HTTP exchanges could appear suspicious [1]. These observations illustrate a difference between detecting unusual traffic and assigning its correct attack type. They also indicate that a functioning capture-and-display pipeline does not guarantee calibrated predictions in a new environment.

The reported experiments do not establish an end-to-end error rate for the complete Auto pipeline. Such an evaluation must include device-routing errors, attacks rejected by the first stage, final attack labels and measured processing latency. File-level partitioning should also be complemented by checks for duplicate flows and shared recording sessions. Repeated trials, class-specific confusion matrices and a benign-heavy deployment test would make the conclusions stronger. Until then, the results support the feasibility of the prototype and its component models within their stated evaluation settings.

## 4 Conclusion

AnomalyNet demonstrates a modular approach to combining attack screening, multiclass labelling and operator-controlled model selection. The thesis reports strong binary scores, but its own results also reveal substantial variation in class coverage and sensitivity to traffic distribution. The principal practical lesson is to assess false alarms and domain transfer alongside F1. Further work should validate the full routed cascade on independent traffic with reproducible feature extraction and explicitly documented class support.

## References

[1] Filippenko D. A. Development of a Network Traffic Intrusion Detection System Based on Machine Learning Methods. Bachelor's thesis. Saratov State University, Saratov, 2026. In Russian; English title translated from the original.

[2] Canadian Institute for Cybersecurity. CIC IoT-DIAD 2024 dataset. University of New Brunswick. https://www.unb.ca/cic/datasets/iot-diad-2024.html (accessed 30 November 2026).

[3] Canadian Institute for Cybersecurity. CIC IoT dataset 2023. University of New Brunswick. https://www.unb.ca/cic/datasets/iotdataset-2023.html (accessed 30 November 2026).

[4] Canadian Institute for Cybersecurity. Intrusion detection evaluation dataset (CIC-IDS2017). University of New Brunswick. https://www.unb.ca/cic/datasets/ids-2017.html (accessed 30 November 2026).

[5] Prokhorenkova L., Gusev G., Vorobev A., Dorogush A. V., Gulin A. CatBoost: unbiased boosting with categorical features. Advances in Neural Information Processing Systems 31, 2018. https://arxiv.org/abs/1706.09516.
