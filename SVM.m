%% 1. Naloži ucno mnozico

trainData = readtable('EEG_features.csv'); % spremeni ime

X_train = trainData{:,1:76};
Y_train = trainData{:,77};

fprintf('Ucna mnozica: %d primerov, %d atributov\n', size(X_train,1), size(X_train,2));

%% 2. Naloži testno mnozico

testData = readtable('EEG_features_Testing.csv'); % spremeni ime

X_test = testData{:,1:76};
Y_test = testData{:,77};

fprintf('Testna mnozica: %d primerov\n', size(X_test,1));

%% 3. Ucenje SVM modela

Mdl = fitcecoc(X_train, Y_train);

%% 4. Napoved na testni mnozici

label = predict(Mdl, X_test);

%% 5. Natancnost
accuracy = sum(label == Y_test) / length(Y_test);

fprintf('Natancnost: %.2f %%\n', accuracy * 100);

%% 6. Confusion matrix
fprintf('\nConfusion matrix:\n');

confMat = confusionmat(Y_test, label)

figure;
confusionchart(confMat);