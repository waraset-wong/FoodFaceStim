function E=noise_edges(P,g)
validateattributes(g,{'numeric'},{'integer','scalar','>=',1,'<=',100});
lo=min(P); span=max(P)-lo+1;
assert(all(span>=g),'Grid too fine for selected area.');
E=lo+round((0:g)'/g.*span);
end
