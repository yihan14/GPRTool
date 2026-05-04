function updateGPRHeatmap(last_data,compaction, lat, lon, alt, timestamp)
%     if(isempty(fieldnames(last_data)))
%         last_data = struct('lat', lat, 'lon', lon, 'alt', alt, 'timestamp', timestamp, 'compaction', compaction);
%         return;
%     end
%     new_data = struct('lat', lat, 'lon', lon, 'alt', alt, 'timestamp', timestamp, 'compaction', compaction);
%     if(last_data.lat == new_data.lat && last_data.lon == new_data.lon)
%         return;
%     end
    last_data = struct('lat', lat, 'lon', lon, 'alt', alt, 'timestamp', timestamp, 'compaction', compaction);
    new_data = struct('lat', lat, 'lon', lon, 'alt', alt, 'timestamp', timestamp, 'compaction', compaction);
    lats = [last_data.lat; new_data.lat];
    lons = [last_data.lon; new_data.lon];
    alts = [last_data.alt; new_data.alt];
    values = [last_data.compaction; new_data.compaction];

    last_data = new_data;
    [xs, ys, ~] = lla2xyz(lats, lons, alts);
    xys = [xs ys];  %assuming constant Z for approximate solution
    distance_moved = norm(xys(1,:)-xys(2,:));
    if(distance_moved > 10)     %skip if distance between scans is bigger than 10 meters
        disp("skipping calculation due to large spacing between scans at lla:");
        disp([lats lons alts]);
        return;
    end
    roller_width = 3;  %in meters
    patch = lines2patches(xys, roller_width);
    gmb_patches = [];
    gmb_patches = [gmb_patches patch];
    gmb_values = [];
    gmb_values = [gmb_values values];
    arrow = line2arrow(xys(end-1:end,:), 1, 0.9);

    colors = zeros(40,3);
    colors(1,:) = [255 255 255]/255;   %background color
    colors(2:10,:) = repmat([255 0 0]/255,9,1);
    colors(11:20,:) = repmat([255 167 0]/255,10,1);
    colors(21:30,:) = repmat([253 218 13]/255,10,1);
    colors(31:40,:) = repmat([44 186 0]/255,10,1);
    heatmap_ppm = 20; %pixel per meter to draw heatmap
    ppm = heatmap_ppm;
    [heatmap, transform] = drawheatmap(gmb_patches, gmb_values, ppm);

    gmb_heatmap = heatmap;

    arrow.Vertices = round(transformpoints(arrow.Vertices, transform));
    gmb_transform = transform;
    gmb_invtransform = inv(transform);
    [H, W, ~] = size(heatmap);
    colormap(UIAxes, colors)
    clim(UIAxes, [60 100]);
    position = round(mean(arrow.Vertices));

    imagesc(UIAxes, heatmap, 'HitTest', 'off');
    hold(UIAxes, 'on');
    plot(UIAxes, arrow, 'FaceColor','black','FaceAlpha',0.7, 'HitTest', 'off');
    text(UIAxes, position(1)-3, position(2), num2str(round(values(2))),"Color","w", "FontSize", 16);
    set(UIAxes, 'YDir','reverse')
    axis(UIAxes,'normal');
    UIAxes.Title.String = 'Gmb Heatmap';
    UIAxes.XLabel.String = 'Distance (m)';
    UIAxes.YLabel.String = 'Width (m)';
    hold(UIAxes, 'off');

    xlim_min = max(0-ppm, position(1)-ppm*20); %20m display before current position after 0
    xlim_max = min(W+ppm, position(1)+ppm*20);  %20m display after current position before last data point
    UIAxes.XLim = [xlim_min xlim_max];
    UIAxes.YLim = [0 H];
    colorbar(UIAxes ,'eastoutside');
    UIAxes.XTick = 0 : ppm : W;
    UIAxes.YTick = 0 : ppm : H;

    labelsX = cell(1,W);
    labelsY = cell(1,H);
    for i = 1 : length(UIAxes.XTick)
        labelsX(i) = {string(i-1)};
    end
    for i = 1 : length(UIAxes.YTick)
        labelsY(i) = {string(i-1)};
    end
    UIAxes.XTickLabel = labelsX;
    UIAxes.YTickLabel = labelsY;            
end