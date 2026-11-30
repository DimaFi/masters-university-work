# AnomalyNet: A Cascaded System for Network Intrusion Detection

## Abstract

Computer networks connect different devices, from smart cameras to personal computers. Their traffic patterns differ, so one detection model may not work equally well for all devices. This paper presents AnomalyNet, a system that uses machine learning to detect suspicious network traffic. It first separates normal traffic from possible attacks and then identifies an attack type. The system provides separate models for Internet of Things devices and general network traffic. The reported tests show a binary F1 score of 0.9941, but also reveal problems with rare attack types and false alarms. The results show why laboratory scores should be considered together with tests on real traffic.

**Keywords:** intrusion detection; network traffic; machine learning; CatBoost; Internet of Things; false alarms.

## 1 Introduction

Home and office networks contain many kinds of devices. A smart camera sends data differently from a laptop or a server. This creates a challenge for an intrusion detection system (IDS), which monitors traffic and warns users about possible attacks. A model trained on one type of traffic may make more mistakes on another.

AnomalyNet was developed during a bachelor's research project at Saratov State University [1]. The aim was to combine traffic analysis, machine learning and a clear user interface. This paper describes its detection process and discusses the main test results. Its contribution is a working system with separate model pipelines for different traffic types. The study does not claim that the system can detect every new or unknown attack.

## 2 Data and Methods

### 2.1 Data preparation

The study uses CIC IoT-DIAD 2024 for the first IoT detection model [2] and CICIoT2023 for an alternative attack classifier [3]. These datasets contain traffic from Internet of Things (IoT) devices. The general network models use CICIDS2017 [4]. Additional training examples from CICIDS2017 and CSE-CIC-IDS2018 support the first IoT attack classifier [1].

Packets are grouped into network flows. Each flow is described by numerical features, such as packet size, time between packets and TCP flags. The system uses a fixed list of 71 features for its first IoT and general network models. The advanced IoT classifier uses another list of 46 features. Missing values are replaced with medians calculated from training data only.

For the main IoT experiment, source files were divided into training, validation and test groups. This approach reduces the risk of placing similar records from one file in different groups. However, BruteForce and Recon examples with only one source file were placed in training only. The test therefore cannot confirm performance on these classes. The binary test group contains 3,974,922 flows, including 38,895 normal flows [1]. This is an attack-heavy laboratory sample, rather than a typical home network.

### 2.2 Detection process

The models use CatBoost, a machine learning method based on decision trees [5]. Detection has two steps. First, a binary model estimates whether a flow is normal or suspicious. If its score reaches a chosen threshold, a second model tries to identify the attack type. A suspicious flow can still produce an alert if the second model cannot give it a reliable label.

AnomalyNet offers several presets. Simple uses two models with 71 features. Advanced uses the first binary model followed by the 46-feature IoT classifier. General Network has its own binary and multiclass models. Auto selects a pipeline using device information from the network map [1]. The interface makes these choices available to the user (Figure 1).

![Figure 1. Detection presets in AnomalyNet. The original interface is in Russian. This screenshot shows the available settings, rather than evidence of detection accuracy.](figures/presets-original.jpg)

The software captures packets with Scapy and displays events through a FastAPI service and a React web interface. It also includes DNS and TLS monitoring. These modules add information about network activity, while the present evaluation focuses on the machine learning models.

## 3 Results and Discussion

Table 1 presents results reported in the thesis [1]. F1 combines precision and recall for a selected class. Macro F1 averages the F1 scores of individual classes, giving each class equal weight. The models use different datasets and tasks, so their scores are not a direct ranking.

Table 1. Results of individual models reported in the thesis.

| Model | Test data | Main result |
| --- | --- | --- |
| IoT binary (Stage1) | IoT-DIAD 2024 | F1 = 0.9941 |
| IoT multiclass (Stage2) | IoT-DIAD 2024 | Macro F1 = 0.3084 |
| Advanced IoT (Stage3) | CICIoT2023 | Macro F1 = 0.8192 |
| General binary | CICIDS2017 | F1 = 0.9984 |
| General multiclass | CICIDS2017 | Macro F1 = 0.9777 |

The first IoT multiclass model has an accuracy of 0.9519, but a macro F1 of only 0.3084. This difference shows that a high overall score can hide problems with less common attack types. The higher Stage3 score comes from a different dataset. It does not prove that replacing Stage2 alone improves the complete system by the same amount.

False alarms are another important issue. A false positive occurs when normal traffic is marked as suspicious. At threshold 0.70, the binary IoT model produces 1,299 false positives among 38,895 normal test flows. Its false-positive rate (FPR) is therefore about 3.34%. Table 2 shows how this rate changes with the threshold. The percentages are calculated from the counts in the thesis.

Table 2. Threshold selection in the binary IoT test; FPR uses 38,895 normal flows.

| Threshold | Attack recall | False positives | FPR |
| --- | --- | --- | --- |
| 0.25 | 0.9961 | 13,379 | 34.40% |
| 0.50 | 0.9923 | 3,158 | 8.12% |
| 0.70 | 0.9887 | 1,299 | 3.34% |
| 0.90 | 0.9850 | 412 | 1.06% |

A higher threshold reduces false alarms, but also misses more attacks. Since about 99% of the test records are attacks, the high binary F1 should not be interpreted as proof of few false alarms in ordinary use.

Controlled demonstrations on virtual machines showed that the capture and alert pipeline worked. However, SSH brute-force traffic could be labelled Recon, while short normal HTTP flows could trigger warnings [1]. These errors illustrate domain shift: real traffic differs from the data used for training.

The component scores do not measure the final accuracy of the whole Auto pipeline. Further testing should include mistakes in device identification, missed attacks at the first step and errors in the final attack label. It should also measure processing speed and use independent normal traffic. These checks are needed before making broad claims about practical protection.

## 4 Conclusion

AnomalyNet combines binary attack detection, attack classification and a web interface in one system. Separate IoT and general network models allow different traffic patterns to be considered. The reported results are promising, but rare classes and false alarms remain important limitations. Future work should test the complete pipeline on independent traffic and improve the balance between attack detection and false alerts.

## References

[1] Filippenko D. A. Development of a Network Traffic Intrusion Detection System Based on Machine Learning Methods. Bachelor's thesis. Saratov State University, 2026. In Russian; title translated.

[2] Canadian Institute for Cybersecurity. CIC IoT-DIAD 2024 dataset. https://www.unb.ca/cic/datasets/iot-diad-2024.html (accessed 30 November 2026).

[3] Canadian Institute for Cybersecurity. CIC IoT dataset 2023. https://www.unb.ca/cic/datasets/iotdataset-2023.html (accessed 30 November 2026).

[4] Canadian Institute for Cybersecurity. CIC-IDS2017 dataset. https://www.unb.ca/cic/datasets/ids-2017.html (accessed 30 November 2026).

[5] Prokhorenkova L., Gusev G., Vorobev A., Dorogush A. V., Gulin A. CatBoost: unbiased boosting with categorical features. Advances in Neural Information Processing Systems 31, 2018. https://arxiv.org/abs/1706.09516.
