clc;
clear;

trainTable = readtable('C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\EEG_features.csv');
testTable  = readtable('C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\EEG_features_Calibration.csv');

[model, results] = trainClassifier(trainTable, testTable);


function [model, results] = trainClassifier(trainData, testData)

% features + label
featNames = trainData.Properties.VariableNames(1:76);

Xtr = trainData(:, featNames);
ytr = trainData.Var77;

Xte = testData(:, featNames);
yte = testData.Var77;

classes = unique(ytr);

% SVM 
model = fitcdiscr(Xtr, ytr, ...
    'DiscrimType','linear', ...
    'Gamma',0, ...
    'FillCoeffs','off', ...
    'ClassNames',classes);

%% TRAIN eval
[predTr, scoreTr] = predict(model, Xtr);

trainAcc = mean(predTr == ytr);

idxTr = ismember(ytr, model.ClassNames);
trueScoresTr = zeros(height(Xtr),1);

for i = 1:height(Xtr)
    trueScoresTr(i) = scoreTr(i, find(model.ClassNames == ytr(i)));
end

fprintf('Train acc: %.4f\n', trainAcc);
fprintf('Train score avg: %.4f\n', mean(trueScoresTr));

%% TEST eval
[predTe, scoreTe] = predict(model, Xte);

testAcc = mean(predTe == yte);

trueScoresTe = zeros(height(Xte),1);

for i = 1:height(Xte)
    trueScoresTe(i) = scoreTe(i, find(model.ClassNames == yte(i)));
end

fprintf('Test acc: %.4f\n', testAcc);
fprintf('Test score avg: %.4f\n', mean(trueScoresTe));

%% confusion matrix
figure;
confusionchart(predTe, yte);
title('Confusion matrix (test)');

cm = confusionmat(yte, predTe);
disp(cm)

%% METRIKE IZ CONFUSION MATRIX (IDENTIFIKACIJA)

numClasses = size(cm,1);

precision = zeros(numClasses,1);
recall = zeros(numClasses,1);
specificity = zeros(numClasses,1);

for i = 1:numClasses
    
    TP = cm(i,i);
    FP = sum(cm(:,i)) - TP;
    FN = sum(cm(i,:)) - TP;
    TN = sum(cm(:)) - TP - FP - FN;
    
    precision(i) = TP / (TP + FP + eps);
    recall(i) = TP / (TP + FN + eps);
    specificity(i) = TN / (TN + FP + eps);
end

macroPrecision = mean(precision);
macroRecall = mean(recall);
macroSpecificity = mean(specificity);

F1 = 2 * (precision .* recall) ./ (precision + recall + eps);
macroF1 = mean(F1);

fprintf('\n--- IDENTIFICATION METRICS ---\n');
fprintf('Macro Precision: %.4f\n', macroPrecision);
fprintf('Macro Recall (Sensitivity): %.4f\n', macroRecall);
fprintf('Macro Specificity: %.4f\n', macroSpecificity);
fprintf('Macro F1-score: %.4f\n', macroF1);

%% ROC (one class vs rest)
target = classes(1);

yTrueBin = (yte == target);

[~, tIdx] = ismember(target, model.ClassNames);

genuine = scoreTe(:, tIdx);

other = setdiff(1:length(classes), tIdx);
impostor = max(scoreTe(:, other), [], 2);

finalScore = genuine - impostor;

[FPR, TPR, ~, AUC] = perfcurve(yTrueBin, finalScore, 1);

figure;
plot(FPR, TPR, 'LineWidth', 2);
axis equal;
axis tight;
grid on;
title(['ROC (AUC = ' num2str(AUC) ')']);
xlabel('FPR');
ylabel('TPR');

%% threshold test
ths = linspace(min(finalScore), max(finalScore), 50);

disp('--- THRESHOLD CHECK ---');

for i = 1:length(ths)
    t = ths(i);

    pred = finalScore >= t;

    TP = sum(pred == 1 & yTrueBin == 1);
    TN = sum(pred == 0 & yTrueBin == 0);
    FP = sum(pred == 1 & yTrueBin == 0);
    FN = sum(pred == 0 & yTrueBin == 1);

    acc = (TP + TN) / length(yTrueBin);

    sens = TP / (TP + FN);
    spec = TN / (TN + FP);

    fprintf('t=%.3f acc=%.3f sens=%.3f spec=%.3f\n', t, acc, sens, spec);
end

%% results
results.trainAcc = trainAcc;
results.testAcc = testAcc;
results.trainScoreMean = mean(trueScoresTr);
results.testScoreMean = mean(trueScoresTe);
results.scores = scoreTe;
results.classes = classes;

end