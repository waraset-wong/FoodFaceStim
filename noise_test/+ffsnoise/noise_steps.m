function steps=noise_steps(cfg)
if nargin==0
    steps=struct('effect','Smear','times',1,'grid',10,'tiles',0,'radius',60,'seed',42);
elseif isfield(cfg,'steps')
    steps=reshape(cfg.steps,1,[]);
else
    a=ffsnoise.noise_steps(); a.radius=cfg.smear_distance_px; a.seed=cfg.seed;
    b=a; b.effect='Grid'; b.grid=cfg.grid_per_side; b.tiles=cfg.tiles_requested_zero_means_all;
    options={a,b,[b a],[a b]};
    steps=options{cfg.mode};
end
end
