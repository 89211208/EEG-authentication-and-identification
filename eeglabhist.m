% EEGLAB history file generated on the 30-Jan-2026
% ------------------------------------------------
[ALLEEG EEG CURRENTSET ALLCOM] = eeglab;
EEG = pop_importdata('dataformat','matlab','nbchan',0,'data','C:\\Users\\Veljko\\Documents\\FAMNIT\\DIPLOMSKA\\eeg-biometric-competition\\Enrollment\\epoch000004.mat','srate',250,'pnts',0,'xmin',0);
[ALLEEG EEG CURRENTSET] = pop_newset(ALLEEG, EEG, 0,'setname','epoch004','gui','off'); 
eeglab redraw;
