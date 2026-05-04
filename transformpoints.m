function [transformed] = transformpoints(points, transform, rowformat)
    if nargin < 3
      rowformat = true;
    end
    if(rowformat)
        [N, ~] = size(points);
        points = [points ones(N,1)];
        transformed = points*transform';
        transformed = transformed(:,1:2);
    else
        [~, N] = size(points);
        points = [points; ones(1,N)];
        transformed = transform*points;
        transformed = transformed(1:2,:);
    end
end