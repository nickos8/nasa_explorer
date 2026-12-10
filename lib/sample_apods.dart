import 'package:nasa_explorer/apod.dart';

const sampleImageApod = Apod(
  date: '2026-12-08',
  title: 'Carina Nebula Complex from Roman Space Telescope',
  explanation: "How do stars form and die? To help answer this question, NASA's new Nancy Grace Roman Space Telescope was deployed to image one of the busiest stellar neighborhoods visible from Earth: the Carina Nebula Complex. The featured image is one of the first taken by the new Roman telescope and reveals previously unseen details in glowing gas and dark dust near young stars.",
  mediaType: 'image',
  imageUrl: 'https://assets.science.nasa.gov/dynamicimage/assets/science/cds/apod/apod/2026/december/Carina_Roman_2000.jpg?w=1200&fit=clip',
  credit: 'NASA, STScI, Caltech/IPAC',
);

const sampleVideoApod = Apod(
  date: '2026-12-09',
  title: 'Gaia Discovers Thousands of Potential Exoplanets',
  explanation: 'Has someone strung up holiday lights across the Milky Way?',
  mediaType: 'video',
  credit: 'ESA/Gaia/DPAC',
);
