% CSV PARSING

csvFile = 'C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\eeg-biometric-competition\Enrollment_Info.csv';

T = readtable(csvFile);

head(T)

rowsToLoad = T.condition == 1;  % Filter rows where condition == 1

epochNames = T.EpochID(rowsToLoad); % Get the EpochIDs for the useful rows


epochsFolder = 'C:\Users\Veljko\Documents\FAMNIT\DIPLOMSKA\eeg-biometric-competition\Enrollment\';  % Load the .mat files

for i = 1:length(epochNames)
    fileToLoad = fullfile(epochsFolder, [epochNames{i}, '.mat']);
    
    %EEG = load(fileToLoad);    % Load the EEG data
    
    disp(epochNames{i})
end