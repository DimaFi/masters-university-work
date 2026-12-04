УДК 004.056

# ANOMALYNET: A CASCADED INTRUSION DETECTION SYSTEM FOR HETEROGENEOUS NETWORKS

***D. A. Filippenko***

*Saratov State University*

**Abstract:** This paper presents AnomalyNet, a network intrusion detection system developed using machine learning. It combines binary attack detection with attack classification and provides separate models for Internet of Things devices and general network traffic. Five CatBoost models are connected through configurable pipelines. The software captures packets, calculates flow features and displays alerts in a web interface. The evaluation reported in the bachelor's thesis gives an F1 score of 0.9941 for the binary IoT model and a macro F1 of 0.8192 for the advanced IoT classifier on their respective test datasets. Software tests and controlled network demonstrations are also described. The results show both the practical value of the implementation and limitations related to false alarms and changes in traffic patterns.

**Keywords:** intrusion detection, network traffic, machine learning, CatBoost, Internet of Things, cascaded classification

# ANOMALYNET: КАСКАДНАЯ СИСТЕМА ОБНАРУЖЕНИЯ ВТОРЖЕНИЙ В НЕОДНОРОДНЫХ СЕТЯХ

***Д. А. Филиппенко***

*Саратовский национальный исследовательский государственный университет имени Н. Г. Чернышевского*

**Аннотация:** В статье представлена система обнаружения сетевых вторжений AnomalyNet, разработанная с использованием машинного обучения. Система сочетает бинарное обнаружение атак с определением их типа и предусматривает отдельные модели для устройств Интернета вещей и обычного сетевого трафика. Пять моделей CatBoost объединены в настраиваемые конвейеры обработки. Программа захватывает пакеты, вычисляет признаки потоков и отображает предупреждения в веб-интерфейсе. В оценке, описанной в бакалаврской работе, получены F1 = 0,9941 для бинарной IoT-модели и Macro F1 = 0,8192 для расширенного IoT-классификатора на соответствующих тестовых наборах. Также описаны программные тесты и контролируемые сетевые демонстрации. Результаты показывают практическую ценность реализации и ограничения, связанные с ложными тревогами и изменением характера трафика.

**Ключевые слова:** обнаружение вторжений, сетевой трафик, машинное обучение, CatBoost, Интернет вещей, каскадная классификация

<!-- newpage -->

## Introduction

Computer networks connect devices with different roles and traffic patterns. Smart cameras and sensors exchange data differently from personal computers and servers. An intrusion detection system (IDS) must recognise suspicious activity within this variety. A model trained on one traffic source may make errors when it processes another source.

AnomalyNet was developed as part of a bachelor's research project at Saratov State University [1]. The aim was to build a system that captures network traffic, applies machine learning models and presents the results to a user. The main tasks were to prepare suitable datasets, implement cascaded classification, connect the models to live capture and evaluate the resulting software. This article presents the implemented architecture and the results of that work. The experiments described below were reported in the thesis; they were not repeated for this article.

The system separates two decisions: whether a flow is suspicious and which attack category it may belong to. It also provides separate pipelines for IoT and general network traffic. This design allows the user to select a suitable model group instead of applying one classifier to every device. The contribution is the integration of capture, feature extraction, configurable models and a web interface. The evaluation concerns labelled attack patterns and does not establish detection of all unknown threats.

## Materials and Methods

**Datasets and preprocessing.** The first IoT binary model and the initial IoT multiclass model use flow-based CIC IoT-DIAD 2024 data [2]. The advanced IoT classifier uses CICIoT2023 [3]. General Network models use CICIDS2017 [4]. Examples from CICIDS2017 and CSE-CIC-IDS2018 were also added to the training data of the initial IoT multiclass model to increase the representation of rare attacks [1]. The validation and test data for that classifier remained from IoT-DIAD.

Data preparation included column-name normalisation, removal of identifying fields and handling of missing or infinite values. Replacement medians were calculated from training data only and then applied to validation and test data. The retained feature list and preprocessing parameters were saved with the models. This supports a consistent input format, although independent reproduction also requires the exact source files and feature mapping.

The main IoT experiment used a file-aware split: source CSV files were assigned to separate groups. BruteForce and Recon classes represented by only one file in the described export were placed in training only. This reduces one source of overlap between partitions but leaves no test evidence for those classes. The binary training group was balanced and contained 549,818 records. Its test group contained 3,974,922 records, including 38,895 benign flows and 3,936,027 attack flows [1]. This is the composition of a laboratory test, rather than a typical operational network.

**Model selection and training.** CatBoost is a gradient boosting method based on decision trees [5]. In the thesis comparison, it achieved a validation F1 of 0.9895, while the reported Random Forest and XGBoost values were approximately 0.96 and 0.97. This supported its selection for the prototype. The training-time figures used different CPU and GPU settings, so they do not provide a controlled comparison of computational speed.

For the first binary model, training used a maximum of 3,000 iterations, a learning rate of 0.05, tree depth 8, L2 regularisation 5 and random seed 42. The loss function was Logloss, and validation AUC guided early stopping with a patience of 200 iterations. The model reached its best iteration at 2,916 [1]. The IoT binary decision threshold was set to 0.70 to reduce false alerts, while the General Network binary model used its own threshold of 0.41.

<!-- newpage -->

**Cascaded classification.** The system contains five trained models: IoT Stage1 Binary, IoT Stage2 Multiclass, IoT Stage3 Advanced, General Network Binary and General Network Multiclass. A binary classifier first estimates whether a flow is suspicious. Flows below its threshold do not need further attack classification. For a suspicious flow, a second classifier may add an attack label. If that classifier cannot assign a reliable category, the initial warning is retained [1].

The Simple pipeline uses Stage1 followed by Stage2. Both work with 71 flow features. Advanced uses Stage1 followed by Stage3, which requires a separate set of 46 IoT features. These additional features are calculated alongside the main feature vector. If they are unavailable, the system retains the Stage1 result. The Routed variant selects Stage2 or Stage3 using flow characteristics, including protocol and service-related information. General Network combines its own binary and multiclass models. In Auto mode, the network map directs IoT devices and unknown nodes to the IoT branch, while personal computers and servers use the general network branch.

**Capture and processing.** The main processing stages are shown in Fig. 1. Scapy captures packets from a network interface. A flow aggregator groups packets by source and destination addresses, ports and protocol, keeping both directions of a connection together. A completed flow is converted into the required numerical features. They include packet-length statistics, time between packets, TCP flag counts and transfer rates. The model adapter arranges values in the order expected by the selected model.

![Fig. 1. Main processing stages and supplementary monitoring in AnomalyNet. Redrawn from the architecture described in the thesis.](figures/architecture.tex)

The Python backend uses FastAPI, while the web interface uses React and TypeScript. The interface contains a dashboard, a live event stream, model settings and a network map. Events are also stored in daily NDJSON history files. Capture on Linux requires network privileges. Windows capture uses Scapy with the Npcap driver and administrator permissions. The thesis identifies Linux as the main target for deployment [1].

DNS monitoring and TLS fingerprinting operate alongside the flow models. The DNS component checks a configurable domain blacklist and patterns associated with generated domain names or tunnelling. The TLS component examines ClientHello information without decrypting application content and records changes in client fingerprints. These observations provide additional context. Their presence does not establish reliable detection of every man-in-the-middle attack.

The implementation also provides PC and Gateway modes on Linux. PC mode monitors the host's traffic, while Gateway mode applies monitoring and response to forwarded traffic. Automatic response uses iptables and supports a configurable trigger, a whitelist and later unblocking. These features are implementation capabilities; their reliability must be assessed separately from classifier scores.

<!-- newpage -->

## Results

**Implemented functions.** AnomalyNet connects packet capture, flow calculation, model inference and event display in one application. The user can choose detection presets through the interface (Fig. 2). The plugin mechanism defines separate interfaces for preprocessing and models, allowing new components to be connected. The thesis describes compatibility checks between their feature schemas [1].

![Fig. 2. Model presets in AnomalyNet. Original interface labels are in Russian.](figures/presets-original.jpg)

**Classifier results.** Table 1 summarises the model-level results reported in the thesis. F1 combines precision and recall for the selected positive class. Macro F1 gives equal weight to the F1 score of each class. These measures answer different questions and should not be treated as interchangeable.

Table 1. Model-level test results reported in the bachelor's thesis.

| Model | Evaluation data | Reported result |
| --- | --- | --- |
| IoT Stage1 Binary | IoT-DIAD 2024 | F1 = 0.9941; AUC = 0.9963 |
| IoT Stage2 Multiclass | IoT-DIAD 2024 | Macro F1 = 0.3084 |
| IoT Stage3 Advanced | CICIoT2023 | Macro F1 = 0.8192 |
| General Network Binary | CICIDS2017 | F1 = 0.9984; FPR = 0.08% |
| General Network Multiclass | CICIDS2017 | Macro F1 = 0.9777 |

**Software testing.** The thesis reports 161 collected test items: 140 passed and 21 were skipped because they required optional dependencies. These checks covered model loading, feature schemas, numerical values, short flows, DNS and TLS processing, device tracking and response logic. They confirm properties of the tested software components, rather than replacing dataset-based classifier evaluation.

<!-- newpage -->

Controlled VPS and virtual-machine demonstrations also tested the working pipeline. Flood traffic produced alerts. However, SSH brute-force traffic could be classified as Recon, and short legitimate HTTP requests could produce warnings [1]. These observations show that detecting suspicious traffic and assigning its exact attack category are separate tasks.

## Discussion

The first IoT multiclass model achieved an accuracy of 0.9519 but a macro F1 of only 0.3084. This difference reveals the effect of class imbalance: strong results for common labels can hide weak results for less represented attacks. Stage3 achieved a higher macro F1 of 0.8192, but it used a different dataset and feature space. The difference therefore does not measure the effect of replacing one stage under otherwise identical conditions.

False alerts are also important for practical use. A false positive is a normal flow marked as suspicious. At threshold 0.70, Stage1 produced 1,299 false positives among 38,895 benign test flows. The resulting false-positive rate (FPR) is approximately 3.34%. Table 2 recalculates this rate from the counts reported in the thesis and shows the trade-off with attack recall.

Table 2. Threshold trade-off for Stage1; FPR uses 38,895 benign test flows.

| Threshold | Attack recall | False positives | FPR |
| --- | --- | --- | --- |
| 0.25 | 0.9961 | 13,379 | 34.40% |
| 0.50 | 0.9923 | 3,158 | 8.12% |
| 0.70 | 0.9887 | 1,299 | 3.34% |
| 0.90 | 0.9850 | 412 | 1.06% |

A higher threshold reduces false alarms but also misses more attacks. About 99% of this test partition consists of attacks. A high attack-positive F1 on that partition does not prove that few warnings will occur in an ordinary network. Threshold selection should use validation data, followed by testing on independent traffic that represents the intended environment.

The live demonstrations illustrate domain shift, meaning a change between training traffic and deployment traffic. Short HTTP connections and SSH activity can differ from the patterns represented in laboratory datasets. Separate model branches address this issue in the design, but the reported component scores do not establish the final accuracy of the complete Auto pipeline. That evaluation must also include device-routing errors and attacks missed by the first classifier.

Reproducibility requires the exact split files, feature definitions and model packages. File-level splitting alone does not exclude every possible overlap between recording sessions. Further evaluation should report class support, confusion matrices and repeated runs. Processing latency and throughput also need direct measurement; they cannot be inferred from F1 or from a working interface. These conditions define the limits of the current results without reducing the value of the implemented prototype.

## Conclusion

AnomalyNet combines cascaded classification, separate traffic-specific models and a web interface for network monitoring. The thesis results support the feasibility of the implementation and show strong binary detection scores within the evaluated datasets. They also reveal difficulties with rare attack classes and false alarms. Future work should test the full routed pipeline on independent traffic and improve the balance between detection and unnecessary warnings.

<!-- newpage -->

## References

[1] Filippenko D. A. Development of a Network Traffic Intrusion Detection System Based on Machine Learning Methods. Bachelor's thesis. Saratov State University, 2026. In Russian; title translated.

[2] Canadian Institute for Cybersecurity. CIC IoT-DIAD 2024 dataset. Available at: https://www.unb.ca/cic/datasets/iot-diad-2024.html (accessed 30 November 2026).

[3] Canadian Institute for Cybersecurity. CIC IoT dataset 2023. Available at: https://www.unb.ca/cic/datasets/iotdataset-2023.html (accessed 30 November 2026).

[4] Canadian Institute for Cybersecurity. CIC-IDS2017 dataset. Available at: https://www.unb.ca/cic/datasets/ids-2017.html (accessed 30 November 2026).

[5] Prokhorenkova L., Gusev G., Vorobev A., Dorogush A. V., Gulin A. CatBoost: unbiased boosting with categorical features. Advances in Neural Information Processing Systems 31, 2018. Available at: https://arxiv.org/abs/1706.09516.

## ДАННЫЕ ОБ АВТОРАХ

Филиппенко Дмитрий Александрович

Магистрант факультета компьютерных наук и информационных технологий

Саратовский национальный исследовательский государственный университет имени Н. Г. Чернышевского

410012, Российская Федерация, г. Саратов, ул. Астраханская, 83

E-mail: dmitfilippenko@yandex.ru

ORCID: https://orcid.org/0009-0002-4018-9824

## ABOUT THE AUTHORS

Dmitry A. Filippenko

Master's student, Faculty of Computer Science and Information Technology

Saratov State University

83, Astrakhanskaya Str., Saratov, 410012, Russian Federation

E-mail: dmitfilippenko@yandex.ru

ORCID: https://orcid.org/0009-0002-4018-9824
