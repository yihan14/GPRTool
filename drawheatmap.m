function [img, transform] = drawheatmap(polygons, values, ppm)
    % Get main direction from first valid patches
    N = length(polygons);
    max_samples = 10;
    angles = zeros(1, min(N, max_samples));
    sample_count = 0;

    for i = 1:min(N, max_samples)
        if ~isempty(polygons(i).Vertices) && size(polygons(i).Vertices, 1) >= 2
            dir = polygons(i).Vertices(2,:) - polygons(i).Vertices(1,:);
            angles(i) = atan2d(dir(2), dir(1));
            sample_count = sample_count + 1;
        end
    end

    % Use median direction angle
    proposed_angle = median(angles(1:sample_count));
    R = angle2rotation(-proposed_angle);

    % Concatenate all polygon points for transformation
    points = zeros(N * 4, 2);
    valid_poly_idx = 0;

    for i = 1:N
        if isempty(polygons(i).Vertices) || size(polygons(i).Vertices,1) < 4
            continue
        end
        valid_poly_idx = valid_poly_idx + 1;
        j = (valid_poly_idx - 1) * 4 + 1;
        points(j:j+3, :) = polygons(i).Vertices;
    end

    % Build transform matrix
    rotation = [R(1,1) R(1,2) 0; R(2,1) R(2,2) 0; 0 0 1];
    points_t = points * rotation(1:2,1:2)';
    translation = [1 0 -min(points_t(:,1)); 0 1 -min(points_t(:,2)); 0 0 1];
    scaling = [ppm 0 0; 0 ppm 0; 0 0 1];
    transform = scaling * translation * rotation;

    % Transform all polygons
    for i = 1:N
        if isempty(polygons(i).Vertices) || size(polygons(i).Vertices,1) < 4
            continue
        end
        j = (i - 1) * 4 + 1;
        polygons(i).Vertices = round(transformpoints(polygons(i).Vertices, transform));
    end

    % Canvas size
    all_points = vertcat(polygons.Vertices);
    bounds = [min(all_points); max(all_points)];
    img = zeros(bounds(2,2)+1, bounds(2,1)+1);

    % Draw image patches
    for i = 1:N
        if isempty(polygons(i).Vertices) || size(polygons(i).Vertices,1) < 4
            continue
        end
        [patch, mask, patch_bounds] = getimagepatch(polygons(i), values(:, i));
        cols = patch_bounds(1,1)+1 : patch_bounds(2,1)+1;
        rows = patch_bounds(1,2)+1 : patch_bounds(2,2)+1;
        img(rows, cols) = img(rows, cols).*(1-mask) + patch.*mask;
    end
end

function [rotation] = angle2rotation(angle)
    rotation = [cosd(angle) -sind(angle); sind(angle) cosd(angle)];
end

function [patch, mask, bounds] = getimagepatch(polygon, values)
    if isempty(polygon.Vertices) || size(polygon.Vertices,1) < 2
            patch = zeros(1); mask = zeros(1); bounds = [0 0; 0 0];
            return
    end
    dir = polygon.Vertices(2,:) - polygon.Vertices(1,:);
    angle = atan2d(dir(2),dir(1));
    R = angle2rotation(-angle);
    rotation = [R(1,1) R(1,2) 0; R(2,1) R(2,2) 0; 0 0 1];
    points_r = transformpoints(polygon.Vertices, rotation);
    translation_x = -min(points_r(:,1));
    translation_y = -min(points_r(:,2));
    translation = [1 0 translation_x; 0 1 translation_y; 0 0 1];
    transform = translation * rotation;   %%Order is important
    
    bounds = [min(polygon.Vertices); max(polygon.Vertices)];
    H1 = bounds(1,2)+1; W1 = bounds(1,1)+1;
    H2 = bounds(2,2)+1; W2 = bounds(2,1)+1;

    points_t = transformpoints(polygon.Vertices, transform);
    bounds_t = [min(points_t); max(points_t)];
    X_t = bounds_t(2,1); Y_t = bounds_t(2,2);

    patch = zeros(H2-H1+1, W2-W1+1);
    mask = zeros(H2-H1+1, W2-W1+1);

    for r = H1:H2
        for c = W1:W2
            xy_t = transformpoints([c-1 r-1], transform);
            if(xy_t(1) < 0 || xy_t(2) < 0 || xy_t(1) > X_t || xy_t(2) > Y_t )
                continue;
            end            
            v_r = xy_t(1)/X_t;
            v = values(2)*v_r + values(1)*(1-v_r);
            patch(r-H1+1,c-W1+1) = v;
            mask(r-H1+1,c-W1+1) = 1;
        end
    end
end