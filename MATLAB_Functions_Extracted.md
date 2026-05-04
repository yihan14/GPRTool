# MATLAB 函数源代码提取 (XML 文档)
来源: /sessions/laughing-keen-mendel/mnt/GPRTool08152025/GPRCompactionTool_FHWA_patched.mlapp
提取自: matlab/document.xml (XML 反序列化后)
================================================================================

## startGPRPlayback — 主播放循环
```matlab
     function startGPRPlayback(app)
            disp('=== startGPRPlayback: START ==='); drawnow limitrate;

            longitude_all = [];
            latitude_all = [];
            altitude_all = [];
            pave_withGPS = [];
            comp_all = [];
            dc_all = [];
            traces_number_per_pass = [];
            slopes = [];
            all_mid_lats = [];
            all_mid_lons = [];
            middle_passes = struct('passes_no',{},'sublane',{},'lat',{},'lon',{},'alt',{},'compaction',{},'DC',{});
            left_passes = struct('passes_no',{},'sublane',{},'lat',{},'lon',{},'alt',{},'compaction',{},'DC',{});
            right_passes = struct('passes_no',{},'sublane',{},'lat',{},'lon',{},'alt',{},'compaction',{},'DC',{});
            app.all_passes_data = struct('passes_no',{},'sublane',{},'lat',{},'lon',{},'alt',{},'compaction',{},'DC',{});
            width_threshold = 1.7; %half of a sublane width

    
            count_pass_no = 1;
            updating_matched_GPS_list = app.matched_gps_namelist;
            updating_matched_GPR_list = app.matched_gpr_namelist;

            % Check if the sum of aggregate percentages adds up to 100
            total_aggpercent = app.aggpercent_1.Value + app.aggpercent_2.Value + app.aggpercent_3.Value + app.aggpercent_4.Value;
            if total_aggpercent ~=100
                opts = struct('WindowStyle','modal','Interpreter','tex');
                h = warndlg('\fontsize{14} Aggregate percentages did not add up to 100.','Warning',opts);
                uiwait(h);
                return;
            else
                app.Agg_dc = (app.aggpercent_1.Value/100*sqrt(app.aggdc_1.Value) + app.aggpercent_2.Value/100*sqrt(app.aggdc_2.Value) ...
                                + app.aggpercent_3.Value/100*sqrt(app.aggdc_3.Value) + app.aggpercent_4.Value/100*sqrt(app.aggdc_4.Value))^2; 
            end
                agg_dc = app.Agg_dc;
                gmm = app.Gmm;
                gse = app.Gse;
                pb = app.Pb;
            fprintf('Total matched files: %d\n', length(updating_matched_GPS_list)); drawnow limitrate;
           for file_idx = 1:length(updating_matched_GPS_list)
                    fprintf('\n--- FILE %d/%d ---\n', file_idx, length(updating_matched_GPS_list)); drawnow limitrate;
                    if app.StopGenerating || ~isvalid(app.GPRCompactionToolUIFigure)
                        break;
                    end
                    while app.IsPaused && ~app.StopGenerating
                        pause(0.1);
                    end
                    if app.StopGenerating || ~isvalid(app.GPRCompactionToolUIFigure)
                        break;
                    end

                    gps_file_name = updating_matched_GPS_list{file_idx}.name;
                    folder = updating_matched_GPS_list{file_idx}.folder; 
                    gps_data = fullfile(folder,gps_file_name);
                    reader = readtable(gps_data,'Delimiter', ',' );

                    gpr_data = updating_matched_GPR_list{file_idx};
                    if isequal(gpr_data, app.calibratefile_name)
                        continue;
                    end

                    fprintf('  loading GPR CSV: %s\n', gpr_data); drawnow limitrate;
                    t0 = tic;
                    data_pave = preprocess_dztoutput(gpr_data);
                    fprintf('  loaded data_pave size=[%d %d] in %.1fs\n', size(data_pave,1), size(data_pave,2), toc(t0)); drawnow limitrate;
                    t1 = tic;
                    pass_segments = splitGPSIntoPasses(app, reader);
                    fprintf('  split -> %d segments in %.2fs\n', numel(pass_segments), toc(t1)); drawnow limitrate;
                    if isempty(pass_segments)
                        disp('  no segments, skipping file'); drawnow limitrate;
                        continue;
                    end

                    CustomFilter_path = 'customfilter.csv';
                    for segment_idx = 1:length(pass_segments)
                        if app.StopGenerating || ~isvalid(app.GPRCompactionToolUIFigure)
                            break;
                        end
                        while app.IsPaused && ~app.StopGenerating
                            pause(0.1);
                        end
                        if app.StopGenerating || ~isvalid(app.GPRCompactionToolUIFigure)
                            break;
                        end

                        fprintf('  segment %d/%d: count_pass_no=%d\n', segment_idx, numel(pass_segments), count_pass_no); drawnow limitrate;
                        t_seg = tic;
                        segment = pass_segments(segment_idx);
                        traces = segment.trace;
                        longitude = segment.longitude;
                        latitude = segment.latitude;
                        altitude = segment.altitude;

                        if numel(traces) < 2
                            continue;
                        end

                        traces_number_per_pass = [traces_number_per_pass; numel(traces)];

                        lats_thisPass = [];
                        lons_thisPass = [];
                        alts_thisPass = [];

                        dc_thisPass = [];
                        comp_thisPass = [];

                        for j = 1:numel(traces)
                            [lats_thisPass, lons_thisPass, alts_thisPass, dc_thisPass, comp_thisPass] = ...
                                appendTraceInterval(app, data_pave, traces(j), longitude(j), latitude(j), ...
                                altitude(j), lats_thisPass, lons_thisPass, alts_thisPass, dc_thisPass, comp_thisPass, ...
                                CustomFilter_path, agg_dc, gmm, gse, pb);
                        end

                        fprintf('    computed %d compaction pts in %.2fs\n', numel(lons_thisPass), toc(t_seg)); drawnow limitrate;
                        if numel(lons_thisPass) < 2 || isempty(comp_thisPass)
                            disp('    too few compaction points, skip'); drawnow limitrate;
                            continue;
                        end
                    % Function to splite sublane
                    p = polyfit(lons_thisPass, lats_thisPass, 1);
                    slope = p(1);
                    slopes = [slopes;slope];
                    average_slope = mean(slopes);%average slope
                    average_slope_pp = (-1)/average_slope;%perpendicular to average slope

                    mid_x = mean(lons_thisPass);% mid-point of this pass
                    mid_y = mean(lats_thisPass);

                    all_mid_lons = [all_mid_lons;mid_x];
                    all_mid_lats = [all_mid_lats;mid_y];

                    if count_pass_no==1
                        %assume first pass is in the right 
                        new_pass = struct('passes_no',count_pass_no,'sublane','r','lat',lats_thisPass,'lon',lons_thisPass,'alt',alts_thisPass,'compaction',comp_thisPass,'DC',dc_thisPass);
                        app.all_passes_data = new_pass;
                        if isempty(app.UserData) || ~isfield(app.UserData, 'initialized') || ~app.UserData.initialized
                            app.UserData.initialized = true;
                            app.UserData.width_threshold = 0;
                            app.UserData.newPassCounter = 0;
                            app.UserData.last_mid_lat1 = [];
                            app.UserData.last_mid_lon1 = [];
                            app.UserData.last_mid_lat2 = [];
                            app.UserData.last_mid_lon2 = [];
                        end
                    else
                        new_pass = struct('passes_no',count_pass_no,'sublane','r','lat', lats_thisPass, 'lon', lons_thisPass, 'alt', alts_thisPass, 'compaction', comp_thisPass,'DC',dc_thisPass);
                        app.all_passes_data(end+1) = new_pass;
                        
                        b_values = all_mid_lats - average_slope * all_mid_lons;
                        [max_b, idx_max] = max(b_values);
                        [min_b, idx_min] = min(b_values);
                        mid_lon1 = all_mid_lons(idx_max); mid_lat1 = all_mid_lats(idx_max);
                        mid_lon2 = all_mid_lons(idx_min); mid_lat2 = all_mid_lats(idx_min);%bottom line mid-point
                        
                        recalculate = isempty(app.UserData.last_mid_lat1) || ...
                          mid_lat1 ~= app.UserData.last_mid_lat1 || ...
                          mid_lon1 ~= app.UserData.last_mid_lon1 || ...
                          mid_lat2 ~= app.UserData.last_mid_lat2 || ...
                          mid_lon2 ~= app.UserData.last_mid_lon2;
                        if recalculate
                            dist = computeLineDistance(app,mid_lat1, mid_lon1, mid_lat2, mid_lon2, average_slope); %update actual lane width
                            if dist > app.UserData.width_threshold
                                app.UserData.width_threshold = dist;
                            end
                            lengths = [];
                            for pass = 1:size(all_mid_lats,1)% assign every pass to a different sublane according to the lane width
                                mid_lat = all_mid_lats(pass);
                                mid_lon = all_mid_lons(pass);
                                dist = computeLineDistance(app,mid_lat, mid_lon, mid_lat2, mid_lon2, average_slope); 
                                lengths = [lengths;dist];
                                if dist>=2/3*width_threshold 
                                    app.all_passes_data([app.all_passes_data.passes_no] == pass).sublane= 'l';
                                elseif dist<=1/3*width_threshold
                                    app.all_passes_data([app.all_passes_data.passes_no] == pass).sublane= 'r';
                                else
                                    app.all_passes_data([app.all_passes_data.passes_no] == pass).sublane= 'm';
                                end
                            end
                            app.UserData.last_mid_lat1 = mid_lat1;
                            app.UserData.last_mid_lon1 = mid_lon1;
                            app.UserData.last_mid_lat2 = mid_lat2;
                            app.UserData.last_mid_lon2 = mid_lon2;
                            app.UserData.newPassCounter = 0;
                        else
                            mid_lat = all_mid_lats(end);
                            mid_lon = all_mid_lons(end);
                            dist = computeLineDistance(app, mid_lat, mid_lon, mid_lat2, mid_lon2, average_slope);
                        
                            if dist >= 2/3 * app.UserData.width_threshold
                                app.all_passes_data(end).sublane = 'l';
                            elseif dist <= 1/3 * app.UserData.width_threshold
                                app.all_passes_data(end).sublane = 'r';
                            else
                                app.all_passes_data(end).sublane = 'm';
```

## DensityandCompaction — 密度/压实计算器
```matlab
        function [dc_corrected, new_compaction] = DensityandCompaction(app, pave_avg, data_copper, CustomFilter_path, agg_dc, gmm, gse, pb)
           cop = mean(data_copper, 1);
           rounded = [256,512,1024,2048];
           [~, idx] = min(abs(length(cop) - rounded.'));
           len_y = rounded(idx);
           cop_trun = truncate(cop); 
        
           %raw dc
           r_TD = max(abs(pave_avg))/max(abs(cop));
           DC_org = ((1+r_TD)/(1-r_TD))^2;
           density_org = ALL_shapefactors(DC_org, 3, agg_dc, gmm, gse,pb,0,1.04)/gmm*100;

           
           %signal instability
           copp = mean(data_copper,1);
           r_TD = max(abs(pave_avg))/max(abs(copp));
           DC_cf = ((1+r_TD)/(1-r_TD))^2;
           density_cf = ALL_shapefactors(DC_cf, 3, agg_dc, gmm, gse,pb,0,1.04)/gmm*100;

           %height correction and find inherent coupling ratio
           [DC_HC , k] = sig_stab_height(pave_avg, data_copper);

           density_HC_coef = ALL_shapefactors(DC_HC, 3, agg_dc, gmm, gse,pb,0,1.04)/gmm*100;
           
           new_compaction = max(0, min(100, density_HC_coef));
           dc_corrected = DC_HC;

        end
```

## interpolateGPS — GPS 插值
```matlab
        function T = interpolateGPS(app,trace,longitude, latitude,altitude,meters,last_trace_idx)
           
            index = [];
            inter_longitude = [];
            inter_latitude = [];
            inter_altitude = [];
            inter_meters = [];
        
            for i = 1:length(trace)
                if i == 1
                    id = trace(i) - 0;
                    k1 = (longitude(2) - longitude(1)) / (trace(2) - trace(1));
                    k2 = (latitude(2) - latitude(1)) / (trace(2) - trace(1));
                    k3 = (meters(2) - meters(1)) / (trace(2) - trace(1));
                    k4 = (altitude(2) - altitude(1)) / (trace(2) - trace(1));
                    inter_longitude(end+1) = longitude(1) - k1 * trace(1);
                    inter_latitude(end+1) = latitude(1) - k2 * trace(1);
                    inter_altitude(end+1) = altitude(1) - k4 * trace(1);
```

## updateGPRHeatmap — GPR 热图更新
```matlab
        function updateGPRHeatmap(app,lats, lons,alts,Comp_all)
        
            [xs, ys, ~] = lla2xyz(lats,lons,alts);
            xys = [xs ys];
            aaa = [];
            for jj=1:2
                aaa = [aaa Comp_all];
            end
            roller_width = 2;  %in meters
            patch = lines2patches(xys, roller_width);
            gmb_values = [];
            gmb_patches = [];
            gmb_patches = [gmb_patches patch];
            values = aaa';
            gmb_values = [gmb_values values];
            arrow = line2arrow(xys(end-1:end,:), 1, 0.9);
            cmap = [0.84,0.83,0.86; 1, 0, 0; 1, 1, 0; 144/255, 238/255,144/255;0,128/255,0]; % 
            breaks = [70, 75, 85, 93, 100]; 
            grey = interp1([breaks(1), breaks(2)], [cmap(1, :); cmap(1, :)], linspace(breaks(1), breaks(2), 75-70));
            red = interp1([breaks(3), breaks(2)], [cmap(2, :); cmap(2, :)], linspace(breaks(3), breaks(2), 85-75));
            yellow_to_green = interp1([breaks(3), breaks(4)], [cmap(3, :); cmap(4, :)], linspace(breaks(3), breaks(4), 93-85));
            green_to_dark_green = interp1([breaks(4), breaks(5)], [cmap(4, :); cmap(5, :)], linspace(breaks(4), breaks(5), 100-93));
            new_cmap = [grey;red; yellow_to_green; green_to_dark_green];
        
            heatmap_ppm = 20; %pixel per meter to draw heatmap
            ppm = heatmap_ppm;
            [heatmap, transform] = drawheatmap(gmb_patches, gmb_values, ppm);
        
            gmb_heatmap = heatmap;
        
            arrow.Vertices = round(transformpoints(arrow.Vertices, transform));
            gmb_transform = transform;
            gmb_invtransform = inv(transform);
            [H, W, ~] = size(heatmap);
        
        
            position = round(mean(arrow.Vertices));
            imagesc(app.UIAxes, heatmap, 'HitTest', 'off');
            hold(app.UIAxes, 'on');
            plot(app.UIAxes, arrow, 'FaceColor','black','FaceAlpha',0.7, 'HitTest', 'off');
        
            latest_pass_comp = Comp_all(end);
            text(app.UIAxes, position(1)-3, position(2), num2str(round(latest_pass_comp,2)),"Color","w", "FontSize", 12);
            app.UIAxes.YDir = 'reverse';
            app.UIAxes.DataAspectRatioMode = 'auto';
            xlabel(app.UIAxes, 'Distance (m)');
            ylabel(app.UIAxes, 'Width (m)');

        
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
            
            app.UIAxes.XLim = [xlim_min xlim_max];
            app.UIAxes.YLim = [0 H];
            
            hold(app.UIAxes, 'off');
            
            c = colorbar(app.UIAxes);
            colormap(app.UIAxes, new_cmap);
            caxis(app.UIAxes, [min(breaks), max(breaks)]);
           
            ticks = [70, 75, 85, 93, 100];
            ticklabels = {'70', '75', '85', '93', '100'};
            app.UIAxes.XTick = 0 : ppm : W;
            app.UIAxes.YTick = 0 : ppm : H;
            labelsX = cell(1,W);
            labelsY = cell(1,H);
            for i = 1 : length(app.UIAxes.XTick)
                labelsX(i) = {string(i-1)};
            end
            for i = 1 : length(app.UIAxes.YTick)
                labelsY(i) = {string(i-1)};
            end
            app.UIAxes.XTickLabel = labelsX;
            app.UIAxes.YTickLabel = labelsY;      
            
            drawnow;
        end

    
    
        function dist_meters = computeLineDistance(app,lat1, lon1, lat2, lon2, slope)
        % computeLineDistance
        % Calculates the perpendicular distance (in meters) between two parallel lines.
        % Each line is defined by a point (lat, lon) and a shared slope.
        % The function finds the perpendicular foot from point1 onto the line passing through point2.
        %
        % Inputs:
        %   lat1, lon1 - latitude and longitude of the first point (line 1)
        %   lat2, lon2 - latitude and longitude of the second point (line 2)
        %   slope      - slope of both parallel lines
        %
        % Output:
        %   dist_meters - perpendicular distance between the two lines (in meters)
        
            % Slope of the perpendicular line
            perp_slope = -1 / slope;
        
            % Solve the intersection (foot of the perpendicular)
            A = [slope, -1; perp_slope, -1];
            B = [slope * lon2 - lat2; perp_slope * lon1 - lat1];
            X = A \ B;
        
            foot_lon = X(1);
            foot_lat = X(2);
        
            % Calculate geodesic distance between point1 and the foot point
            wgs84 = wgs84Ellipsoid("m");
            dist_meters = distance(foot_lat, foot_lon, lat1, lon1, wgs84);
        end
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn2(app)

            tabs = app.TabGroup.Children;
            for i = 1:length(tabs)
                components = tabs(i).Children;
                for j = 1:length(components)
                    if isprop(components(j), 'FontSize')
```

================================================================================

## 关于未在 XML 中找到的函数

### 2. preprocess_dztoutput
**状态**: 在 XML 中被调用，但函数定义不在 mlapp 内
**位置**: /sessions/laughing-keen-mendel/mnt/GPRTool08152025/preprocess_dztoutput.m (独立 .m 文件)

### 5. drawheatmap
**状态**: 在 XML 中被调用 3 次，但函数定义不在 mlapp 内
**调用位置**: updateGPRHeatmap 函数内部
**推断**: 可能来自 MATLAB Mapping Toolbox 或其他外部库

### 6. lines2patches
**状态**: 在 XML 中被调用 2 次，但函数定义不在 mlapp 内
**调用形式**: `lines2patches(xys, roller_width)` 和 `lines2patches_skip(xys, roller_width)`
**推断**: 自定义函数，可能在其他 .m 文件中或需要额外的工具箱


================================================================================

## readtable 调用统计

**总计**: 1 次调用

### 调用详情:
- **函数**: startGPRPlayback
- **文件**: 来自 mlapp XML (gps 数据读取)
- **代码**: `reader = readtable(gps_data,'Delimiter', ',' )`
