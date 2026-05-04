function Gmb=ALL_shapefactors(epsilonAC,epsilonB,epsilonS,Gmm,Gsb,Pb,u,v) %this is just the ALL model equation with the possibility to change the factors
Gmb=(((epsilonAC-epsilonB)./((1+v).*epsilonAC+(u-v).*epsilonB))-((1-epsilonB)./(1+(u-v).*epsilonB+v.*epsilonAC)))./...
    (((epsilonS-epsilonB)./(epsilonS+(u-v).*epsilonB+v.*epsilonAC)).*((1-Pb)./Gsb)-...
    ((1-epsilonB)./(1+(u-v).*epsilonB+v.*epsilonAC)./Gmm));
end
    
    