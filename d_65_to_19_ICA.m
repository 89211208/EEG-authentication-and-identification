% EEGLAB history file generated on the 15-Feb-2026
% ------------------------------------------------

%poti do CSV in mape z epochami
csvFile = 'C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\eeg-biometric-competition\Calibration_Info.csv';
epochFolder = 'C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\eeg-biometric-competition\Calibration\';

%preberi CSV
T = readtable(csvFile);

%filtriraj samo condition = 1
T = T(T.Task == 1 , :);

%seznam epoch
epochIDs = T.EpochID;

%tabela za featureje
FeatureTable = [];

%frekvenčni pasovi
bands = [4 8;
         8 14;
         14 26;
         26 40];

%ICA cache
ica_weights = [];
ica_sphere = [];

%progress
totalEpochs = length(epochIDs);

[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;

%loop skozi vse epoche
for i = 1:length(epochIDs)

%progress izpis
fprintf('Processing epoch %d / %d (%s) | remaining: %d\n', ...
        i, totalEpochs, epochIDs{i}, totalEpochs-i);

%ime epohe
epochName = epochIDs{i};

%dinamična pot do .mat
filepath = fullfile(epochFolder,[epochName '.mat']);

EEG = pop_importdata('dataformat','matlab','nbchan',0,'data',filepath,'srate',250,'pnts',0,'xmin',0);

EEG=pop_chanedit(EEG, 'load', {'C:\\Users\\Veljko\\Documents\\FAMNIT\\DIPLOMSKA\\standard_65.ced','filetype','autodetect'});

{EEG.chanlocs.labels}'
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

EEG = pop_eegfiltnew(EEG, 'locutoff', 0.5);
EEG = pop_eegfiltnew(EEG, 'hicutoff', 80);
EEG = pop_eegfiltnew(EEG, 'locutoff',49,'hicutoff',51,'revfilt',1);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

%ICA se izračuna samo prvič
if isempty(ica_weights)

EEG = pop_runica(EEG, 'icatype', 'runica', 'extended',1,'interrupt','on','pca',61);

ica_weights = EEG.icaweights;
ica_sphere = EEG.icasphere;

else

%uporabi isti ICA
EEG.icaweights = ica_weights;
EEG.icasphere = ica_sphere;
EEG = eeg_checkset(EEG);

end

[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

EEG = pop_iclabel(EEG, 'default');
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

EEG = pop_select( EEG, 'channel',{'FP1','FP2','F7','F3','FZ','F4','F8','T7','C3','Cz','C4','T8','P7','P3','PZ','P4','P8','O1','O2'});
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 1,'setname','locs19','gui','off'); 

%IZKLOPLJENO ZA HITROST
%eeglab redraw;

%   Avtokorelacija

Fs = EEG.srate;
maxlag = Fs * 2;
nCh = size(EEG.data,1); %število kanalov

for ch = 1:nCh
    x = EEG.data(ch,:);
    x = x - mean(x);                 % odstrani DC
    [r, lags] = xcorr(x, maxlag, 'coeff');
end

%   FFT Avtokorelacije

%priprava feature vectorja
nBands = size(bands,1);
features = zeros(1,nCh*nBands);
col = 1;

for ch = 1:nCh
    x = EEG.data(ch,:);
    x = x - mean(x);                 % odstrani DC
    
    [r, lags] = xcorr(x, maxlag, 'coeff');
    
    % FFT avtokorelacije
    r_pos = r(lags >= 0);           % samo pozitivni lagi
    Y = fft(r_pos);
    f = (0:length(Y)-1) * (Fs / length(Y));

    %izračun mean po frekvenčnih pasovih
    for b = 1:nBands
        
        idx = f >= bands(b,1) & f <= bands(b,2);
        
        features(col) = mean(abs(Y(idx)));
        
        col = col + 1;
        
    end

end

%pridobi subject number
subStr = T.SubjectID{i};
subNum = str2double(subStr(4:end));

%sestavi vrstico featurejev
FeatureRow = [features subNum];

%dodaj v tabelo
FeatureTable = [FeatureTable ; FeatureRow];

end

%shrani feature tabelo
writematrix(FeatureTable,'EEG_features_Calibration.csv');