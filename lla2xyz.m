function [Xs, Ys ,Zs] = lla2xyz(lats, lons, alts)
    % Using ECEF convention
    a = 6378137;            % radius in meters
    e = 8.1819190842622e-2; % eccentricity
    esq = e*e;
    N = a./sqrt(1-esq*sind(lats).^2);
    Xs = round((N+alts).*cosd(lats).*cosd(lons),2);
    Ys = round((N+alts).*cosd(lats).*sind(lons),2);
    Zs = round(((1-esq)*N+alts).*sind(lats),2);

% 	Ns = R./sqrt(1 - E*sind(lats).^2);
% 	Xs = (Ns+alts).*cosd(lats).*cosd(lons);
% 	Ys = (Ns+alts).*cosd(lats).*sind(lons);
%     Zs = ((1-E)*Ns + alts).*sind(lats);
%     ecef = round([Xs Ys],2);
% Assuming earth is a cricle. Only works for mapping small regions
% Xs = R * cos(latlons(:,2));
% Ys = R * cos(latlons(:,1));
% ecef = round([Xs Ys],2);
end