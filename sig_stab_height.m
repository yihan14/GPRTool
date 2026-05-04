function [dc_corrected , k] = sig_stab_height(preprocessed_pave, preprocessed_copp)
% code combining signal instability and height corrections
prev_copp = mean(preprocessed_copp,1); %A-scan of the copper plate before height correction
prev_amp_c = max(abs(prev_copp)); %reflection amplitude of copper plate before height correction
prev_amp = max(abs(preprocessed_pave(:,round(0.25*(size(preprocessed_pave,2))):end)),[],2); %assuming coupling pulse is in the first quarter of the A-scan always so we're excluding it
prev_ratio = (prev_amp/prev_amp_c); %ratio of Ap/Ac before height correction
prev_dc =  ((1 + prev_ratio) ./ (1 - prev_ratio)) .^ 2; %dielectric constant before height correction
pave = customfilter(preprocessed_pave, 'customfilter.csv'); %this is convolution filtering function for signal stability, derive once use always
copp = mean(customfilter(preprocessed_copp, 'customfilter.csv'),1); %%A-scan of the copper plate after signal stability algorithm

% for h_c which is height of antenna above copper plate
[max_c , antenna_height] = max(abs(copp)); %no problem with coupling pulse because copper will always be the biggest peak
[max_coupl_c , coupling_height1] = max(abs(copp(1:round(0.25*(size(copp,2)))))); %coupling pulse is in the first quarter of the signal
h_c = antenna_height - coupling_height1; %this is the height of the antenna above copper plate

% for p_c which is height of antenna above pavement (changing)
[max_p , pave_height] = max(abs(pave(:,round(0.25*(size(pave,2))):end)),[],2); %excluding coupling pulse
[max_coupl_p , coupling_height2] = max(abs(pave(:,1:round(0.25*(size(pave,2))))),[],2); %only for coupling pulse region
p_c = pave_height + round(0.25*(size(pave,2))) - 1 - coupling_height2; %antenna height above pavement 

amp_c = max(abs(copp)); %copper reflection amplitude after signal stability algorithm
amp = max(abs(pave(:,round(0.25*(size(preprocessed_pave,2))):end)), [], 2);%.*coef; %pavement reflection amplitudes after signal stability algorithm
k= (h_c./p_c).^-0.5; %height correction factors at each scan
ratio = (amp ./ amp_c) .* k; %Ap/Ac after height correction 
dc_corrected = ((1 + ratio) ./ (1 - ratio)) .^ 2; 
end


