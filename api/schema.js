// The 2017 Launchpad schema as deployed (lambda/production), on graphql-yoga instead of graphql-tools.
import { createSchema } from 'graphql-yoga';

const typeDefs = `
  type Query {
    allFish: [Fish]
    fish (index: Int): Fish
  }

  type Fish {
    name: String
    picture: String
    description: String
  }
`;

const resolvers = {
  Query: {
    allFish: () => fish,
    fish: (root, { index }) => {
      if (Number.isInteger(index)) {
        return fish[index] || {
          name: "undefined Fish",
          picture: "https://upload.wikimedia.org/wikipedia/commons/thumb/9/99/Unofficial_JavaScript_logo_2.svg/1200px-Unofficial_JavaScript_logo_2.svg.png",
          description: "unable to load at this time. Please check your fishing line and try again"
        };
      }
      return fish[Math.floor(Math.random() * fish.length)];
    },
  },
};

export const schema = createSchema({ typeDefs, resolvers });

const fish = [{
  name: "Goldfish",
  picture: "https://upload.wikimedia.org/wikipedia/commons/e/e9/Goldfish3.jpg",
  description: "golden, small, forgetful"
}, {
  name: "Marlin",
  picture: "https://upload.wikimedia.org/wikipedia/commons/b/b9/Atlantic_blue_marlin.jpg",
  description: "hoping you're having a pleasent evening! Thank you! Ok, bye!"
}, {
  name: "Snapper",
  picture: "https://upload.wikimedia.org/wikipedia/commons/thumb/b/b7/Red_Snapper.jpg/220px-Red_Snapper.jpg",
  description: "the Uber for fish"
}, {
  name: "Fangtooth Fish",
  picture: "https://upload.wikimedia.org/wikipedia/commons/a/a4/Anoplogaster_cornuta_2.jpg",
  description: "literally the worst. Ugh."
}, {
  name: "Seahorses",
  picture: "https://upload.wikimedia.org/wikipedia/commons/9/9c/Seahorse_Skeleton_Macro_8_-_edit.jpg",
  description: "not even a fish..."
}, {
  name: "Fishburners",
  picture: "https://fishburners.org/wp-content/themes/wp-fishburners-3.1/img/stamp-icon-circle.png",
  description: "a community of like minded fish looking to grow"
}];
