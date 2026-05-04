% Created on 1/14/2023 by Yihan
% Both gif and last_frame figure will be saved
% Axes haven't been set

clc;
clear all;

section_name = 'A';

% input original GPR data (without Triming)
GPR_file_dir = strcat('C:\Users\83479\Box\GPR Team\Data\SMA_processed\trimmedGPR\section',section_name,'\last_files_original_GPR\*.csv');
gpr_namelist = dir(GPR_file_dir);

% input GPS data (with Triming)
GPS_file_dir = strcat('C:\Users\83479\Box\GPR Team\Data\SMA_processed\trimmedGPS\Section_',section_name,'\last_files\*.csv');
gps_namelist = dir(GPS_file_dir);

if section_name == 'A'
    %SMA sectionA
    agg_dc = 5.97;
    gmm = 2.460;
    gse = 2.713;
    pb = 0.060;
    c = 'ATLAS_518_SMA_001.csv';
elseif section_name == 'B'
    % SMA sectionB
	agg_dc = 5.90;
	gmm = 2.433;
	gse = 2.683;
	pb = 0.063;
    c = 'ATLAS_518_SMA_001.csv';
elseif section_name == 'C'
    % SMA sectionC
    agg_dc = 7.11;
	gmm = 2.444;
	gse = 2.742;
	pb = 0.063;
    c = 'ATLAS_518_SMA_001.csv';
elseif section_name == 'D'
    %SMA sectionD
    agg_dc = 8.10;
    gmm = 2.431;
    gse = 2.705;
    pb = 0.064;
    c = 'ATLAS_518_SMA_060.csv';
elseif section_name == 'E'
    % SMA sectionE
    agg_dc = 7.49;
    gmm = 2.464;
    gse = 2.758;
    pb = 0.070;
    c = 'ATLAS_518_SMA_060.csv';
elseif section_name == 'F'
    % SMA sectionF
    agg_dc = 7.47;
    gmm = 2.445;
    gse = 2.723;
    pb = 0.068;
    c = 'ATLAS_518_SMA_060.csv';
end


reader = readtable(c, 'ReadVariableNames', 0);
c= table2array(reader);
data1 = c(3:size(c,1), 2:size(c,2));
data_copper= transpose(data1);
for row = 1:size(data_copper,1) 
    data_copper(row,:) = data_copper(row,:) - ones(1,size(data_copper(row,:),2))*mean(data_copper(row,:));
end 
preprocessed_copp = data_copper;
copper_Ascan = mean(data_copper,1);
copper_Ascan = copper_Ascan - mean(copper_Ascan);
[max_coupl_c , ~] = max(abs(copper_Ascan(1:round(0.25*(size(copper_Ascan,2)))))); %coupling pulse is in the first quarter of the signal

traces_all = [];
longitude_all = [];
latitude_all = [];
altitude_all = [];
pave_withGPS = [];

%%
for i=1:length(gpr_namelist)
    % input GPR data one by one
    gpr_file_name = gpr_namelist(i).name;
    folder = gpr_namelist(i).folder; 
    gpr_data = fullfile(folder,gpr_file_name);
    reader = readtable(gpr_data, 'ReadVariableNames', 0);
    c= table2array(reader);
    data1 = c(3:size(c,1), 2:size(c,2));
    data_pave = transpose(data1);
    for row = 1:size(data_pave,1) 
        data_pave(row,:) = data_pave(row,:) - ones(1,size(data_pave(row,:),2))*mean(data_pave(row,:));
    end
    
    % find corresponding GPS data
    fileName = gpr_file_name;
    parts = strsplit(fileName, '_'); 
    lastPart = parts{end}; 
    numericPart = sscanf(lastPart, '%d'); 
    
    gps_file_name = strcat(section_name, '_', num2str(sprintf('%03d', numericPart)),'.csv');
    folder = gps_namelist(i).folder; 
    gps_data = fullfile(folder,gps_file_name);
    reader = readtable(gps_data, 'ReadVariableNames', 0);
    reader = cell2table(reader.Var2);
    gps2 = table2array(reader);
    gps2 = split(gps2,',');
    gps2 = cell2table(gps2);
    traces = str2double(gps2.gps22);
    longitude = str2double(gps2.gps23);
    latitude = str2double(gps2.gps24);
    altitude = str2double(gps2.gps25);

    %find scans with gps
    for j = 1:size(traces)
        trace = traces(j);
        pave_withGPS = [pave_withGPS; data_pave(trace,:)];
    end
    traces_all = [traces_all;traces];
    longitude_all = [longitude_all; longitude];
    latitude_all = [latitude_all; latitude];
    altitude_all = [altitude_all; altitude];
end
data_pave_all = pave_withGPS;
%% calculate DC for every passes
DC = [];
lats = [];
lons = [];
alts = [];
compaction = [];
trace_number = [];
density = [];
h = figure;
filename = strcat(section_name,'_animated','.gif');
for i = 1:size(data_pave_all,1)
    lala = i;
%     if i==149
%         continue
%     end
%     i
    last_data = struct('lat', lats, 'lon', lons, 'alt', alts, 'compaction', compaction);
    [max_coupl_p , ~] = max(abs(data_pave_all(i,1:round(0.25*(size(data_pave_all,2)))))); %coupling pulse is in the first quarter of the signal
    corr_factor = max_coupl_c / max_coupl_p;
    normalized_pave = data_pave_all(i,:) * (max_coupl_c / max_coupl_p);
    %preprocessed_pave = normalized_pave; 
    preprocessed_pave = data_pave_all(i,:);
    %normalized_pave = normalize_sig(data_pave,data_copper);
    prev_copp = mean(preprocessed_copp,1); %A-scan of the copper plate before height correction
    prev_amp_c = max(abs(prev_copp)); %reflection amplitude of copper plate before height correction
    prev_amp = max(abs(preprocessed_pave(:,round(0.25*(size(preprocessed_pave,2))):end)),[],2); %assuming coupling pulse is in the first quarter of the A-scan always so we're excluding it
    prev_ratio = (prev_amp/prev_amp_c); %ratio of Ap/Ac before height correction
    prev_dc =  ((1 + prev_ratio) ./ (1 - prev_ratio)) .^ 2; %dielectric constant before height correction
    pave = customfilter(preprocessed_pave, 'customfilter.csv'); %this is convolution filtering function for signal stability, derive once use always
    copp = mean(customfilter(preprocessed_copp, 'customfilter.csv'),1);
    %pave = preprocessed_pave;
    %copp = mean(preprocessed_copp);
    % for h_c which is height of antenna above copper plate
    [max_c , antenna_height] = max(abs(copp)); %no problem with coupling pulse because copper will always be the biggest peak
    [max_coupl_c , coupling_height1] = max(abs(copp(1:round(0.25*(size(copp,2)))))); %coupling pulse is in the first quarter of the signal
    h_c = antenna_height - coupling_height1; %this is the height of the antenna above copper plate
    % for p_c which is height of antenna above pavement (changing)
    [max_p , pave_height] = max(abs(pave(:,round(0.25*(size(pave,2))):end)),[],2); %excluding coupling pulse
    [max_coupl_p , coupling_height2] = max(abs(pave(:,1:round(0.25*(size(pave,2))))),[],2); %only for coupling pulse region
    p_c = pave_height + round(0.25*(size(pave,2))) - 1 - coupling_height2; %antenna height above pavement 
    amp_c = max(abs(copp)); %copper reflection amplitude after signal stability algorithm
    amp = max(abs(pave(:,round(0.25*(size(preprocessed_pave,2))):end)), [], 2); %pavement reflection amplitudes after signal stability algorithm
    k= (h_c./p_c).^-0.5; %height correction factors at each scan
    ratio = (amp ./ amp_c) .* k; %Ap/Ac after height correction 
    dc = ((1 + ratio) ./ (1 - ratio)) .^ 2; 
    DC = [DC; dc];
    new_density = ALL(dc, 3, agg_dc, gmm, gse, pb);
    new_compaction = max(0,min(100,new_density/gmm*100));%density is less than 100
    density = [density; new_density];
    compaction = [compaction; new_compaction];
    lats = [lats; latitude_all(i)];
    lons = [lons; longitude_all(i)];
    alts = [alts; altitude_all(i)];
    %trace_number = [trace_number;new_traces(i)];
    new_data = struct('lat', lats, 'lon', lons, 'alt', alts, 'compaction', compaction);
    
    if i==1
        continue
    end
    [xs, ys, ~] = lla2xyz(new_data.lat,new_data.lon,new_data.alt);
    xys = [xs ys];  %assuming constant Z for approximate solution
    
    aaa = []; %make compaction value be 2 column

    for i=1:2
        aaa = [aaa compaction];
    end
    roller_width = 3;  %in meters
    patch = lines2patches(xys, roller_width);
    gmb_patches = [];
    gmb_patches = [gmb_patches patch];
    gmb_values = [];
    values = aaa';
    gmb_values = [gmb_values values];
    arrow = line2arrow(xys(end-1:end,:), 1, 0.9); % path, head_width, head_length
    
    heatmap_ppm = 20; %pixel per meter to draw heatmap
    ppm = heatmap_ppm;
    [heatmap, transform] = drawheatmap(gmb_patches, gmb_values, ppm);

    gmb_heatmap = heatmap;

    arrow.Vertices = round(transformpoints(arrow.Vertices, transform));
    gmb_transform = transform;
    gmb_invtransform = inv(transform);
    [H, W, ~] = size(heatmap);

    
    position = round(mean(arrow.Vertices));%the position of arrow

    imagesc(heatmap, 'HitTest', 'off');
    hold('on');
    plot(arrow, 'FaceColor','black','FaceAlpha',0.7, 'HitTest', 'off');
    text(position(1)-3, position(2), num2str(round(compaction(lala-1),2)),"Color","w", "FontSize", 12);
    set(gca,'YDir','reverse');
    axis('normal');
    title('Heatmap');
    xlabel('Distance');
    
    % position(1) is the x coordinate of arrow
    % zoom out the axes
    if (position(1)-ppm*20)<0
        xlim_min = max(0, position(1)-ppm*20);
    else
        xlim_min = min(0, position(1)-ppm*20);
    end
    
    if (W-(position(1)+ppm*20))<0
        xlim_max = min(W, position(1)+ppm*20);
    else
        xlim_max = max(W, position(1)+ppm*20);
    end
%     xlim_min = max(0-ppm, position(1)-ppm*20); %20m display before current position after 0
%     xlim_max = min(W+ppm, position(1)+ppm*20);  %20m display after current position before last data point
    xlim([xlim_min xlim_max]);
    ylim([0 H]);
    
    ylabel('Width');
    hold('off');
    set(gcf, 'position', [355 380 900 400])
    
    % settings for colorbar
    cmap = [128/255, 128/255, 128/255; 1, 0, 0; 1, 1, 0; 144/255, 238/255,144/255;0,128/255,0]; % grey-red-yellow-green
    breaks = [70, 75, 85, 93, 100]; 

    grey = interp1([breaks(1), breaks(2)], [cmap(1, :); cmap(1, :)], linspace(breaks(1), breaks(2), 75-70));
    red = interp1([breaks(3), breaks(2)], [cmap(2, :); cmap(2, :)], linspace(breaks(3), breaks(2), 85-75));

    yellow_to_green = interp1([breaks(3), breaks(4)], [cmap(3, :); cmap(4, :)], linspace(breaks(3), breaks(4), 93-85));
    green_to_dark_green = interp1([breaks(4), breaks(5)], [cmap(4, :); cmap(5, :)], linspace(breaks(4), breaks(5), 100-93));

    new_cmap = [grey;red; yellow_to_green; green_to_dark_green];

    heatmap_ppm = 20; %pixel per meter to draw heatmap
    colormap(new_cmap);

    caxis([min(breaks), max(breaks)]);

    c = colorbar;

    ticks = [70, 75, 85, 93, 100];
    ticklabels = {'70', '75', '85', '93', '100'};
    set(c, 'Ticks', ticks, 'TickLabels', ticklabels); 
    % set color range
    caxis([70,100])
    
    
    set(gca,'ytick',[]);
    set(gca,'xtick',[]);
    drawnow
    frame = getframe(h); 
    im = frame2im(frame); 
    [imind,cm] = rgb2ind(im,256);
    if lala == 2
        imwrite(imind,cm,filename,'gif', 'Loopcount',inf); 
    else
        imwrite(imind,cm,filename,'gif','WriteMode','append');
    end
    
end

last_frame_data = frame(end).cdata;

imwrite(last_frame_data, strcat(section_name,'_last_frame','.png'));