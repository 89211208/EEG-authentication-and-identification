clc;
clear;

%% load data
trainTable = readtable('C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\EEG_features.csv');
testTable  = readtable('C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\EEG_features_Calibration.csv');

targetUser = trainTable.Var77(1);

[model, results] = trainAuthenticator(trainTable, testTable, targetUser);


function [model, results] = trainAuthenticator(trainData, testData, targetUser)

%% features + labels
featNames = trainData.Properties.VariableNames(1:76);
 
Xtr = table2array(trainData(:, featNames));
Xte = table2array(testData(:, featNames));

ytr = trainData.Var77;
yte = testData.Var77;

%% normalize (train stats only)
mu = mean(Xtr);
sigma = std(Xtr);
sigma(sigma == 0) = 1;

Xtr = (Xtr - mu) ./ sigma;
Xte = (Xte - mu) ./ sigma;

%% PCA (reduce noise / dimensions)
[coeff, Xtr_pca, ~] = pca(Xtr);

numComp = min(20, size(Xtr_pca,2));

Xtr_pca = Xtr_pca(:,1:numComp);
Xte_pca = Xte * coeff;
Xte_pca = Xte_pca(:,1:numComp);

%% binary problem (1 user vs rest)
ytr_bin = double(ytr == targetUser);
yte_bin = double(yte == targetUser);

%% normalize again (helps cosine)
Xtr_pca = normalize(Xtr_pca);
Xte_pca = normalize(Xte_pca);

%% build user template
template = mean(Xtr_pca(ytr_bin == 1, :), 1);
template = template / (norm(template) + eps);

%% scores
scoreTe = cosineScore(Xte_pca, template);

%% score distribution
figure;
histogram(scoreTe(yte_bin==1), 30); hold on;
histogram(scoreTe(yte_bin==0), 30);
legend('Genuine','Impostors');
title('Score Distribution');
grid on;

fprintf('\n[SCORES]\n');
fprintf('Genuine mean = %.4f | std = %.4f\n', mean(scoreTe(yte_bin==1)), std(scoreTe(yte_bin==1)));
fprintf('Impostor mean = %.4f | std = %.4f\n', mean(scoreTe(yte_bin==0)), std(scoreTe(yte_bin==0)));

%% ROC + EER
[FPR, TPR, T, ~] = perfcurve(yte_bin, scoreTe, 1);

FNR = 1 - TPR;
[~, idx] = min(abs(FPR - FNR));

threshold = T(idx);
EER = FPR(idx);

figure;
plot(FPR, TPR, 'LineWidth', 2); hold on;
plot(FPR(idx), TPR(idx), 'ro', 'MarkerSize', 10);
axis equal;
axis tight;
grid on;
title('ROC + EER');

fprintf('\nEER = %.4f\n', EER);

%% prediction
predTe = scoreTe >= threshold;

%% confusion matrix
TP = sum(predTe & yte_bin);
TN = sum(~predTe & ~yte_bin);
FP = sum(predTe & ~yte_bin);
FN = sum(~predTe & yte_bin);

figure;
confusionchart(logical(yte_bin), logical(predTe));
title('Confusion Matrix');

fprintf('\nCONFUSION\n');
fprintf('TP=%d TN=%d FP=%d FN=%d\n', TP, TN, FP, FN);

%% final metrics
testAcc = (TP + TN) / length(yte_bin);
FAR = FP / (FP + TN);
FRR = FN / (FN + TP);

fprintf('\nRESULTS\n');
fprintf('Threshold = %.4f\n', threshold);
fprintf('Accuracy  = %.4f\n', testAcc);
fprintf('FAR       = %.4f\n', FAR);
fprintf('FRR       = %.4f\n', FRR);

%% output
model.template = template;
model.threshold = threshold;

results.testAcc = testAcc;
results.FAR = FAR;
results.FRR = FRR;
results.EER = EER;

end


%% cosine similarity
function score = cosineScore(X, template)

score = zeros(size(X,1),1);

for i = 1:size(X,1)
    score(i) = dot(X(i,:), template) / ...
        ((norm(X(i,:)) * norm(template)) + eps);
end

end