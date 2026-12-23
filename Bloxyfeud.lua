--[[=========================================================
  Feud Helper v3.0 (Auto + Live Search + قاعدة أسئلة مؤكدة) | R_kurd99

  جديد في v3.0:
   - قاعدة "أسئلة مؤكدة" (QMAP): أكثر من 25 سؤال كلاسيكي من Family Feud
     مع إجاباته الصحيحة، ويطابق حتى لو تغيّرت صياغة السؤال قليلاً.
   - محرك بحث جديد: نقاط لكل كلمة (الكلمات المفتاحية 3 نقاط، كلمات
     العنوان/الإجابات نقطة) + دعم الجمع (animal/animals).
   - إزالة النتائج المكررة، والأعلى نقاطاً يظهر أولاً.
   - مواضيع جديدة + ربط كلمة "animal" بمواضيع الحيوانات.
   - (نفس مزايا v2.3: بحث تلقائي أثناء الكتابة، وضع تلقائي ⚡، نسخ بالضغط)
=========================================================]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local env = (typeof(getgenv) == "function" and getgenv()) or _G

-- منع التشغيل المزدوج
if env.FEUD_HELPER_KILL then
	pcall(env.FEUD_HELPER_KILL)
	env.FEUD_HELPER_KILL = nil
end

local alive, conns = true, {}
local function track(c) conns[#conns + 1] = c return c end

--=========================================================
-- 1) قاعدة "أسئلة مؤكدة": سؤال كامل = أفضل 8 إجابات
--=========================================================
local function qnorm(s)
	s = tostring(s):lower():gsub("[^%w%s]", " "):gsub("%s+", " ")
	return s:match("^%s*(.-)%s*$")
end

local QSRC = {
	{ "name something friends might compete to see who can throw the farthest", "Ball|Rock|Frisbee|Javelin|Stick|Football|Paper airplane|Dart" },
	{ "name an animal that would be difficult to hide in an apartment", "Elephant|Giraffe|Horse|Cow|Lion|Bear|Snake|Monkey" },
	{ "name something stuck on a family fridge", "Photos|Magnets|Notes|Drawings|Coupons|Grocery list|Calendar|Recipes" },
	{ "name something you do before going to bed", "Brush teeth|Read|Watch TV|Shower|Check phone|Pray|Set alarm|Turn off lights" },
	{ "name something you do while driving", "Listen to music|Check phone|Eat|Talk|Drink coffee|Sing|Use GPS|Get mad" },
	{ "name a reason someone would call 911", "Fire|Accident|Crime|Heart attack|Robbery|Someone hurt|Burglary|Emergency" },
	{ "name something you find under couch cushions", "Coins|Crumbs|Remote control|Money|Candy|Dust|Keys|Toys" },
	{ "name something kids hate doing", "Homework|Chores|Going to bed|Cleaning their room|Brushing teeth|Eating vegetables|Sharing|Baths" },
	{ "name something people are afraid of", "Spiders|Heights|The dark|Snakes|Death|Clowns|Ghosts|Public speaking" },
	{ "name something people collect", "Stamps|Coins|Cards|Shells|Rocks|Dolls|Comic books|Antiques" },
	{ "name something you eat with your hands", "Pizza|Burger|French fries|Sandwich|Fried chicken|Tacos|Chips|Cookies" },
	{ "name something you do when it rains", "Stay inside|Sleep|Watch movies|Read a book|Play games|Hot chocolate|Umbrella|Listen to music" },
	{ "name something in a glovebox", "Registration|Insurance papers|Maps|Sunglasses|Tissues|Flashlight|Pen|Car manual" },
	{ "name something you do at a party", "Dance|Eat|Drink|Talk|Play games|Music|Cake|Take pictures" },
	{ "name something you lose all the time", "Keys|Phone|Wallet|Glasses|Remote control|Socks|Umbrella|Pencil" },
	{ "name something you would find in a womans purse", "Wallet|Phone|Keys|Lipstick|Tissues|Gum|Makeup|Hand sanitizer" },
	{ "name something you do on a first date", "Dinner|Movie|Talk|Coffee|Walk|Drinks|Flowers|Kiss" },
	{ "name something that makes you laugh", "Jokes|Funny videos|Friends|Memes|Comedies|Pranks|Tickling|Babies" },
	{ "name something you do in an elevator", "Stand|Check phone|Stare|Talk|Press buttons|Wait|Hold the door|Avoid eye contact" },
	{ "name something you do when you are bored", "Phone|Watch TV|Sleep|Eat|Play games|Read|Daydream|Social media" },
	{ "name something you do in the shower", "Sing|Wash your hair|Shave|Think|Wash your face|Brush your teeth|Dance|Relax" },
	{ "name something you do on the weekend", "Sleep in|Go shopping|Watch movies|Play sports|Relax|See friends|Do chores|Eat out" },
	{ "name something you buy at a gas station", "Gas|Snacks|Drinks|Coffee|Cigarettes|Lottery tickets|Air freshener|Ice" },
	{ "name something you do on an airplane", "Sleep|Watch movies|Read|Eat|Listen to music|Look out the window|Talk|Play games" },
	{ "name something you do in a swimming pool", "Swim|Dive|Splash|Float|Play games|Sunbathe|Race|Handstands" },
	{ "name something you would find in a school backpack", "Books|Pencils|Phone|Lunch|Homework|Gum|Calculator|Crumbs" },
}

--=========================================================
-- 2) قاعدة البيانات
--=========================================================
local RAW = {
	{ "Compete: throw farthest", "throw,farthest,distance,compete", "Ball|Rock|Frisbee|Javelin|Stick|Football|Paper airplane|Dart" },
	{ "Hard-to-hide animal", "hide,apartment,hidden", "Elephant|Giraffe|Horse|Cow|Lion|Bear|Snake|Monkey" },
	{ "Stuck on fridge", "stuck,magnet,fridge,fridge door", "Photos|Magnets|Notes|Drawings|Coupons|Grocery list|Calendar|Recipes" },
	{ "Before bed", "bed,bedtime", "Brush teeth|Read|Watch TV|Shower|Check phone|Pray|Set alarm|Turn off lights" },
	{ "While driving", "driving,drive", "Listen to music|Check phone|Eat|Talk|Drink coffee|Sing|Use GPS|Get mad" },
	{ "Call 911 reasons", "911,emergency", "Fire|Accident|Crime|Heart attack|Robbery|Someone hurt|Burglary|Emergency" },
	{ "Under couch cushions", "couch,cushion,sofa", "Coins|Crumbs|Remote control|Money|Candy|Dust|Keys|Toys" },
	{ "Kids hate doing", "kids,hate", "Homework|Chores|Going to bed|Cleaning their room|Brushing teeth|Eating vegetables|Sharing|Baths" },
	{ "People fear", "afraid,fear,scared,phobia", "Spiders|Heights|The dark|Snakes|Death|Clowns|Ghosts|Public speaking" },
	{ "Collections", "collect,collection", "Stamps|Coins|Cards|Shells|Rocks|Dolls|Comic books|Antiques" },
	{ "Eat with hands", "hands,fingers", "Pizza|Burger|French fries|Sandwich|Fried chicken|Tacos|Chips|Cookies" },
	{ "When it rains", "rain,rains,raining", "Stay inside|Sleep|Watch movies|Read a book|Play games|Hot chocolate|Umbrella|Listen to music" },
	{ "Glovebox", "glovebox,glove box,glove compartment", "Registration|Insurance papers|Maps|Sunglasses|Tissues|Flashlight|Pen|Car manual" },
	{ "At a party", "party,celebration", "Dance|Eat|Drink|Talk|Play games|Music|Cake|Take pictures" },
	{ "Womans purse", "purse,handbag", "Wallet|Phone|Keys|Lipstick|Tissues|Gum|Makeup|Hand sanitizer" },
	{ "First date", "first date,date,dating", "Dinner|Movie|Talk|Coffee|Walk|Drinks|Flowers|Kiss" },
	{ "Makes you laugh", "laugh,funny,humor", "Jokes|Funny videos|Friends|Memes|Comedies|Pranks|Tickling|Babies" },
	{ "In an elevator", "elevator,lift", "Stand|Check phone|Stare|Talk|Press buttons|Wait|Hold the door|Avoid eye contact" },
	{ "When bored", "bored", "Phone|Watch TV|Sleep|Eat|Play games|Read|Daydream|Social media" },
	{ "In the shower", "shower,bathe", "Sing|Wash hair|Shave|Think|Wash face|Brush teeth|Dance|Relax" },
	{ "Weekend activities", "weekend,day off", "Sleep in|Go shopping|Watch movies|Play sports|Relax|See friends|Do chores|Eat out" },
	{ "Gas station buys", "gas station,petrol", "Gas|Snacks|Drinks|Coffee|Cigarettes|Lottery tickets|Air freshener|Ice" },
	{ "On an airplane", "airplane,flight", "Sleep|Watch movies|Read|Eat|Listen to music|Look out window|Talk|Play games" },
	{ "In a pool", "pool,swimming", "Swim|Dive|Splash|Float|Play games|Sunbathe|Race|Handstands" },
	{ "School backpack", "backpack,school bag", "Books|Pencils|Phone|Lunch|Homework|Gum|Calculator|Crumbs" },
	{ "At night", "night,nighttime", "Sleep|Watch TV|Read|Phone|Snack|Brush teeth|Dream|Study" },
	{ "Car trunk", "trunk,boot", "Spare tire|Jumper cables|Groceries|Jack|Tools|Sports gear|Emergency kit|Blanket" },
	{ "Roblox games", "roblox,obby", "Obby|Adopt Me|Brookhaven|Piggy|Blox Fruits|Murder Mystery|Tower of Hell|Simulator" },
	{ "Kitchen", "kitchen,cook", "Refrigerator|Stove|Sink|Oven|Microwave|Dishwasher|Table|Toaster" },
	{ "Bathroom", "bathroom,restroom,washroom", "Toilet|Sink|Shower|Bathtub|Mirror|Towel|Toothbrush|Soap" },
	{ "Bedroom", "bedroom,sleep", "Bed|Pillow|Dresser|Closet|Lamp|Blanket|TV|Nightstand" },
	{ "Living room", "living room,livingroom,lounge", "Couch|TV|Coffee table|Lamp|Rug|Remote|Pillows|Fireplace" },
	{ "Garage", "garage", "Car|Tools|Bicycle|Lawn mower|Ladder|Boxes|Paint|Workbench" },
	{ "Things in a fridge", "fridge,refrigerator", "Milk|Eggs|Butter|Cheese|Leftovers|Juice|Ketchup|Vegetables" },
	{ "Laundry", "laundry,washing", "Detergent|Washing machine|Dryer|Basket|Bleach|Dryer sheets|Iron|Hangers" },
	{ "Cleaning supplies", "clean,cleaning,chore", "Vacuum|Broom|Mop|Bleach|Sponge|Spray|Trash bags|Paper towels" },
	{ "Garden / Yard", "garden,yard,lawn", "Grass|Flowers|Shovel|Lawn mower|Hose|Fence|Trees|Soil" },
	{ "Toolbox", "toolbox,tool", "Hammer|Screwdriver|Wrench|Pliers|Nails|Tape measure|Screws|Drill" },
	{ "Classroom / School", "classroom,school", "Desk|Teacher|Whiteboard|Chair|Books|Pencil|Clock|Backpack" },
	{ "School supplies", "school supply,school supplies,stationery", "Pencil|Pen|Notebook|Eraser|Backpack|Ruler|Scissors|Highlighter" },
	{ "School subjects", "subject,class,major", "Math|English|Science|History|Art|PE|Music|Geography" },
	{ "College / University", "college,university,dorm", "Textbooks|Dorm|Exams|Professors|Debt|Graduation|Library|Campus" },
	{ "Office", "office,cubicle,workplace", "Computer|Desk|Chair|Printer|Coffee|Pens|Paper|Phone" },
	{ "Jobs", "job,occupation,profession,career", "Teacher|Doctor|Nurse|Police officer|Firefighter|Lawyer|Chef|Engineer" },
	{ "Excuses for being late", "late,excuse,skip", "Traffic|Overslept|Alarm|Car trouble|Sick|Weather|Train|Emergency" },
	{ "Pets", "pet,pets,animal", "Dog|Cat|Fish|Bird|Hamster|Rabbit|Turtle|Snake" },
	{ "Farm animals", "farm animal,barnyard,farm,animal", "Cow|Pig|Chicken|Horse|Sheep|Goat|Duck|Rooster" },
	{ "Zoo / wild animals", "zoo,jungle,safari,wild animal,animal", "Lion|Elephant|Monkey|Giraffe|Tiger|Zebra|Bear|Hippo" },
	{ "Ocean creatures", "ocean,sea animal,marine,sea,animal", "Shark|Whale|Dolphin|Octopus|Jellyfish|Crab|Turtle|Starfish" },
	{ "Insects / Bugs", "bug,insect,bugs", "Ant|Bee|Butterfly|Mosquito|Spider|Fly|Ladybug|Beetle" },
	{ "Dinosaurs", "dinosaur,dino", "T-Rex|Triceratops|Stegosaurus|Velociraptor|Brachiosaurus|Pterodactyl|Ankylosaurus|Spinosaurus" },
	{ "Flowers", "flower,flowers", "Rose|Sunflower|Tulip|Daisy|Lily|Orchid|Daffodil|Carnation" },
	{ "Trees", "tree,trees", "Oak|Pine|Maple|Palm|Birch|Willow|Redwood|Cedar" },
	{ "Weather", "weather", "Rain|Snow|Sun|Wind|Thunderstorm|Clouds|Fog|Tornado" },
	{ "Sky", "sky", "Sun|Clouds|Birds|Stars|Moon|Airplanes|Rainbow|Kites" },
	{ "Camping / Forest", "forest,camping,camp,woods", "Tent|Campfire|Sleeping bag|Flashlight|Marshmallows|Bug spray|Trees|Backpack" },
	{ "Beach", "beach", "Sand|Towel|Sunscreen|Umbrella|Ocean|Swimsuit|Seashells|Chairs" },
	{ "Fruit", "fruit", "Apple|Banana|Orange|Strawberry|Grapes|Watermelon|Pineapple|Mango" },
	{ "Vegetables", "vegetable,veggie", "Carrot|Broccoli|Potato|Corn|Tomato|Lettuce|Onion|Peas" },
	{ "Breakfast food", "breakfast", "Eggs|Bacon|Pancakes|Cereal|Toast|Waffles|Sausage|Oatmeal" },
	{ "Fast food place", "fast food,burger,drive thru", "McDonald's|Burger King|Wendy's|Taco Bell|KFC|Subway|Chick-fil-A|Popeyes" },
	{ "Pizza toppings", "pizza", "Pepperoni|Cheese|Mushrooms|Sausage|Onions|Olives|Peppers|Bacon" },
	{ "Ice cream flavor", "ice cream", "Vanilla|Chocolate|Strawberry|Mint chip|Cookies and cream|Cookie dough|Rocky road|Butter pecan" },
	{ "Sandwich", "sandwich", "PB&J|Ham|Turkey|Cheese|BLT|Tuna|Grilled cheese|Chicken" },
	{ "Drinks", "drink,beverage", "Water|Soda|Coffee|Milk|Juice|Tea|Beer|Lemonade" },
	{ "Candy", "candy,sweets", "Chocolate|M&Ms|Skittles|Snickers|Reese's|Gummy bears|Twix|Kit Kat" },
	{ "Snacks", "snack", "Chips|Popcorn|Cookies|Crackers|Pretzels|Candy|Fruit|Nuts" },
	{ "Desserts", "dessert", "Ice cream|Cake|Pie|Cookies|Brownies|Cupcakes|Cheesecake|Donuts" },
	{ "Pasta / Italian food", "pasta,italian", "Spaghetti|Pizza|Lasagna|Mac and cheese|Fettuccine|Ravioli|Garlic bread|Penne" },
	{ "Soup", "soup", "Chicken noodle|Tomato|Vegetable|Mushroom|Clam chowder|French onion|Minestrone|Broccoli cheddar" },
	{ "Cheese", "cheese", "Cheddar|Mozzarella|Swiss|Parmesan|American|Provolone|Feta|Brie" },
	{ "Condiments / Sauces", "condiment,sauce,dressing", "Ketchup|Mustard|Mayonnaise|Ranch|BBQ sauce|Hot sauce|Soy sauce|Relish" },
	{ "Coffee shop", "coffee shop,cafe,starbucks", "Coffee|Latte|Muffin|Tea|Croissant|Espresso|Pastry|Wi-Fi" },
	{ "Bakery", "bakery,bread", "Bread|Donuts|Cake|Cookies|Croissant|Muffins|Bagels|Pies" },
	{ "Seafood", "seafood,fish", "Shrimp|Salmon|Crab|Lobster|Tuna|Cod|Oysters|Scallops" },
	{ "Spices / Herbs", "spice,herb,seasoning", "Salt|Pepper|Garlic|Cinnamon|Oregano|Paprika|Basil|Cumin" },
	{ "Worn on the head", "on your head,on head,hat", "Hat|Cap|Helmet|Beanie|Crown|Wig|Headband|Hood" },
	{ "Clothing", "clothing,clothes,wear,outfit", "Shirt|Pants|Socks|Shoes|Underwear|Jacket|Hat|Dress" },
	{ "Shoes / Footwear", "shoe,shoes,footwear,sneakers", "Sneakers|Boots|Sandals|High heels|Flip-flops|Slippers|Loafers|Cleats" },
	{ "Jewelry / Accessories", "jewelry,accessory,accessories", "Ring|Necklace|Bracelet|Earrings|Watch|Sunglasses|Belt|Scarf" },
	{ "Makeup / Cosmetics", "makeup,cosmetics,beauty", "Lipstick|Mascara|Foundation|Eyeliner|Blush|Eyeshadow|Concealer|Nail polish" },
	{ "Body parts", "body part,body", "Hands|Feet|Eyes|Ears|Nose|Mouth|Legs|Head" },
	{ "Park / Playground", "playground,park", "Swings|Slide|Seesaw|Monkey bars|Sandbox|Bench|Trees|Grass" },
	{ "Circus", "circus", "Clown|Elephant|Acrobat|Trapeze|Tent|Popcorn|Lion|Juggler" },
	{ "Hospital", "hospital", "Doctor|Nurse|Bed|Patient|Needle|Medicine|Wheelchair|Monitor" },
	{ "Airport", "airport,airplane", "Airplane|Luggage|Pilot|Security|Ticket|Gate|Passengers|Flight attendant" },
	{ "Grocery store", "grocery,supermarket", "Cart|Cashier|Milk|Bread|Eggs|Fruit|Meat|Bags" },
	{ "Gym", "gym,workout,exercise", "Treadmill|Weights|Dumbbells|Mirror|Bench|Towel|Water bottle|Trainer" },
	{ "Movie theater", "movie,cinema,theater", "Popcorn|Screen|Seats|Soda|Candy|Tickets|Trailers|Darkness" },
	{ "Bank", "bank", "Money|Teller|Vault|ATM|Safe|Cash|Pens|Security guard" },
	{ "Restaurant", "restaurant", "Waiter|Menu|Table|Food|Chairs|Kitchen|Silverware|Tip" },
	{ "Library", "library", "Books|Librarian|Shelves|Quiet|Computers|Desks|Magazines|Cards" },
	{ "Farm", "farm,barn", "Tractor|Barn|Hay|Crops|Farmer|Animals|Fence|Silo" },
	{ "Hotel", "hotel,motel", "Bed|Towels|Keycard|Pool|TV|Elevator|Lobby|Room service" },
	{ "Police / Crime", "police,cop,crime", "Badge|Handcuffs|Sirens|Patrol car|Gun|Radio|Ticket|Uniform" },
	{ "Firefighter", "fire,firefighter", "Hose|Fire truck|Ladder|Helmet|Axe|Water|Smoke|Hydrant" },
	{ "Dentist", "dentist,teeth", "Drill|Toothbrush|Floss|Chair|X-ray|Mirror|Braces|Toothpaste" },
	{ "Salon / Barber", "barber,haircut,salon", "Scissors|Clippers|Comb|Mirror|Chair|Shampoo|Cape|Hairdryer" },
	{ "Museum", "museum,exhibit", "Paintings|Statues|Dinosaurs|Art|History|Tour guide|Tickets|Quiet" },
	{ "Concert", "concert,festival", "Music|Crowd|Stage|Lights|Speakers|Tickets|Drinks|Band" },
	{ "Car / vehicle", "car part,car,vehicle", "Wheels|Steering wheel|Engine|Seats|Brakes|Windshield|Doors|Radio" },
	{ "Train / Subway", "train,subway,metro", "Tracks|Seats|Tickets|Conductor|Station|Doors|Windows|Schedule" },
	{ "Road trip", "road trip,travel,vacation", "Snacks|Music|GPS|Gas|Luggage|Water|Camera|Sunglasses" },
	{ "Countries", "country,countries,nation", "USA|Canada|Mexico|France|Italy|Japan|UK|Brazil" },
	{ "Sports", "sport", "Football|Basketball|Baseball|Soccer|Tennis|Golf|Hockey|Swimming" },
	{ "Musical instruments", "instrument", "Guitar|Piano|Drums|Violin|Trumpet|Flute|Saxophone|Clarinet" },
	{ "Superheroes", "superhero,super hero", "Superman|Batman|Spider-Man|Iron Man|Wonder Woman|Hulk|Captain America|Flash" },
	{ "Cartoon characters", "cartoon,disney", "Mickey Mouse|SpongeBob|Bugs Bunny|Tom and Jerry|Scooby-Doo|Donald Duck|Bart Simpson|Pikachu" },
	{ "Apps / Social media", "social media,app", "YouTube|TikTok|Instagram|Facebook|Snapchat|Twitter|Discord|WhatsApp" },
	{ "Video games", "video game,game console,gamer", "Minecraft|Fortnite|Mario|Call of Duty|Roblox|GTA|Pokemon|Zelda" },
	{ "Board games", "board game,tabletop", "Monopoly|Chess|Scrabble|Clue|Checkers|Life|Risk|Battleship" },
	{ "Card games", "card game,cards", "Uno|Poker|Blackjack|Solitaire|Go Fish|Rummy|Hearts|Spades" },
	{ "Fantasy creatures", "fantasy,mythical", "Dragon|Unicorn|Vampire|Werewolf|Mermaid|Phoenix|Fairy|Goblin" },
	{ "Holidays", "holiday", "Christmas|Halloween|Thanksgiving|Easter|New Year's|Valentine's Day|Fourth of July|St. Patrick's Day" },
	{ "Halloween", "halloween,spooky,scary", "Candy|Costume|Pumpkin|Ghost|Witch|Vampire|Skeleton|Bats" },
	{ "Christmas", "christmas,xmas", "Tree|Santa|Gifts|Snow|Lights|Stockings|Ornaments|Reindeer" },
	{ "Wedding", "wedding", "Cake|Bride|Groom|Ring|Dress|Flowers|Music|Dancing" },
	{ "Birthday party", "birthday,party", "Cake|Balloons|Presents|Candles|Music|Friends|Games|Pizza" },
	{ "Morning routine", "morning,wake up", "Brush teeth|Shower|Breakfast|Coffee|Get dressed|Make bed|Alarm|Check phone" },
	{ "Baby", "baby", "Diapers|Bottle|Crib|Pacifier|Stroller|Toys|Blanket|Wipes" },
	{ "Things people lose", "lose,lost", "Keys|Phone|Wallet|Glasses|Remote|Socks|Umbrella|Jewelry" },
	{ "Purse / Wallet / Pocket", "purse,wallet,pocket,handbag", "Money|Keys|Phone|ID|Credit card|Gum|Lipstick|Tissues" },
	{ "Things you do in line", "line,queue,waiting,wait", "Check phone|Wait|Talk|Read|Complain|Check watch|Listen to music|Sigh" },
	{ "Planets / Space", "space,planet,nasa,astronomy", "Mars|Jupiter|Saturn|Earth|Venus|Mercury|Neptune|Uranus" },
	{ "Colors", "color,colour", "Red|Blue|Green|Yellow|Black|Purple|Orange|Pink" },
	{ "Red things", "red", "Apple|Fire truck|Blood|Rose|Strawberry|Tomato|Stop sign|Heart" },
	{ "Yellow things", "yellow", "Banana|Sun|Lemon|School bus|Corn|Duck|Taxi|Cheese" },
	{ "Green things", "green", "Grass|Leaves|Frog|Money|Broccoli|Lettuce|Cucumber|Apple" },
	{ "Blue things", "blue", "Sky|Ocean|Jeans|Water|Blueberry|Eyes|Whale|Sapphire" },
	{ "White / Bright things", "white", "Snow|Milk|Paper|Clouds|Teeth|Salt|Cotton|Pearl" },
	{ "Black / Dark things", "black", "Night|Coal|Tires|Ink|Shadow|Coffee|Crow|Cat" },
	{ "Round things", "round,circle", "Ball|Wheel|Sun|Moon|Clock|Pizza|Coin|Orange" },
	{ "Hot things", "hot", "Sun|Fire|Stove|Oven|Coffee|Lava|Soup|Summer" },
	{ "Cold things", "cold,freezing", "Ice|Snow|Ice cream|Winter|Freezer|Water|Penguin|Refrigerator" },
	{ "Soft things", "soft", "Pillow|Blanket|Cotton|Cloud|Teddy bear|Cat|Marshmallow|Wool" },
	{ "Hard things", "hard", "Rock|Diamond|Metal|Brick|Glass|Wood|Bone|Ice" },
	{ "Sharp things", "sharp", "Knife|Scissors|Needle|Glass|Razor|Sword|Thorns|Saw" },
	{ "Heavy things", "heavy", "Elephant|Truck|Rock|Piano|House|Anchor|Car|Ship" },
	{ "Light things", "lightweight,feather", "Feather|Paper|Balloon|Bubble|Leaf|Cotton|Air|Smoke" },
	{ "Things that fly", "fly,flies,flying", "Birds|Airplanes|Butterflies|Helicopters|Kites|Bats|Bees|Balloons" },
	{ "Sticky things", "sticky", "Glue|Tape|Honey|Gum|Syrup|Candy|Peanut butter|Jelly" },
	{ "Loud things", "loud,noisy", "Music|Thunder|Fireworks|Siren|Alarm clock|Baby|Horn|Dog barking" },
	{ "Smelly things", "smell,stink", "Garbage|Skunk|Feet|Fish|Rotten eggs|Diaper|Dirty socks|Armpits" },
}

--=========================================================
-- 3) بناء القواعد
--=========================================================
local STOP = {}
for _, w in ipairs({
	"name","something","someone","somewhere","thing","things","people","person",
	"would","could","should","that","this","with","without","from","your","yours",
	"you","the","and","who","whom","what","which","might","may","their","them",
	"they","have","has","had","are","is","was","were","for","see","seen","can",
	"when","where","why","how","tell","tells","give","gives","make","makes",
	"get","gets","find","finds","like","likes","all","every","any","its","into",
	"out","off","over","under","being","be","do","does","did","an","a","to","of",
}) do STOP[w] = true end

local function addWord(set, w)
	if #w < 2 then return end
	set[w] = true
	if not w:find("-", 1, true) then
		set[w .. "s"] = true
		set[w .. "es"] = true
		if w:sub(-1) == "s" and #w > 3 then set[w:sub(1, -2)] = true end
		if w:sub(-2) == "es" and #w > 4 then set[w:sub(1, -3)] = true end
	end
end

local DB = {}
for _, e in ipairs(RAW) do
	local kws, ans = {}, {}
	for k in e[2]:gmatch("[^,]+") do kws[#kws + 1] = k:match("^%s*(.-)%s*$") end
	for a in e[3]:gmatch("[^|]+") do ans[#ans + 1] = a:match("^%s*(.-)%s*$") end
	local kwset, wset = {}, {}
	for _, kw in ipairs(kws) do
		for w in kw:lower():gmatch("[%w%-']+") do addWord(kwset, w) end
	end
	for w in e[1]:lower():gmatch("[%w%-']+") do addWord(wset, w) end
	for _, a in ipairs(ans) do
		for w in tostring(a):lower():gmatch("[%w%-']+") do addWord(wset, w) end
	end
	DB[#DB + 1] = { title = e[1], kws = kws, ans = ans, kwset = kwset, wset = wset }
end

local QMAP, QLIST = {}, {}
for _, e in ipairs(QSRC) do
	local key = qnorm(e[1])
	local ans = {}
	for a in e[2]:gmatch("[^|]+") do ans[#ans + 1] = a:match("^%s*(.-)%s*$") end
	local toks = {}
	for w in key:gmatch("%S+") do if not STOP[w] then toks[#toks + 1] = w end end
	QMAP[key] = { title = "⭐ " .. e[1], ans = ans }
	QLIST[#QLIST + 1] = { key = key, toks = toks, ans = ans }
end

--=========================================================
-- 4) البحث
--=========================================================
local function norm(s)
	s = tostring(s):lower()
	s = s:gsub("[^%w%s]", " ")
	s = s:gsub("%s+", " ")
	return " " .. s .. " "
end

local function hasKw(q, kw)
	if q:find(" " .. kw .. " ", 1, true) then return true end
	if q:find(" " .. kw .. "s ", 1, true) then return true end
	if q:find(" " .. kw .. "es ", 1, true) then return true end
	return #kw > 3 and q:find(" " .. kw, 1, true) ~= nil
end

local function search(text)
	local qn = qnorm(text)
	local qt = {}
	local qset = {}
	for w in qn:gmatch("%S+") do
		if not STOP[w] then
			qt[#qt + 1] = w
			qset[w] = true
			if w:sub(-1) == "s" and #w > 3 then qset[w:sub(1, -2)] = true end
			if w:sub(-2) == "es" and #w > 4 then qset[w:sub(1, -3)] = true end
		end
	end
	local q = " " .. qn .. " "

	local res = {}
	if QMAP[qn] then
		res[#res + 1] = { e = { title = QMAP[qn].title, ans = QMAP[qn].ans }, sc = 1000, i = 0 }
	end
	for _, qe in ipairs(QLIST) do
		if #qe.toks > 0 then
			local hits = 0
			for _, w in ipairs(qe.toks) do if qset[w] then hits = hits + 1 end end
			local ratio = hits / #qe.toks
			if ratio >= 0.6 then
				res[#res + 1] = { e = { title = "⭐ " .. qe.key, ans = qe.ans }, sc = 500 + math.floor(ratio * 100), i = 0 }
			end
		end
	end
	for i, e in ipairs(DB) do
		local sc = 0
		for _, w in ipairs(qt) do
			if e.kwset[w] then sc = sc + 3
			elseif e.wset[w] then sc = sc + 1 end
		end
		for _, kw in ipairs(e.kws) do
			if kw:find(" ", 1, true) and hasKw(q, kw) then sc = sc + 4 end
		end
		if sc >= 2 then res[#res + 1] = { e = e, sc = sc, i = i } end
	end
	table.sort(res, function(a, b)
		if a.sc ~= b.sc then return a.sc > b.sc end
		return a.i < b.i
	end)
	local seen, out = {}, {}
	for _, r in ipairs(res) do
		local key = table.concat(r.e.ans, "|")
		if not seen[key] then
			seen[key] = true
			out[#out + 1] = r
		end
	end
	return out
end

--=========================================================
-- 5) الواجهة
--=========================================================
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 6)
	c.Parent = o
end

local gui = Instance.new("ScreenGui")
gui.Name = "FeudHelper"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 10000
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

do
	local function tryParent(parent)
		if not parent then return false end
		local ok = pcall(function() gui.Parent = parent end)
		return ok and gui.Parent == parent
	end
	local parented = false
	if typeof(gethui) == "function" then
		local okH, h = pcall(gethui)
		if okH then parented = tryParent(h) end
	end
	if not parented then
		local okC, cg = pcall(function() return game:GetService("CoreGui") end)
		if okC then parented = tryParent(cg) end
	end
	if not parented then
		gui.Parent = LP:WaitForChild("PlayerGui")
	end
end

local function kill()
	if not alive then return end
	alive = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	conns = {}
	pcall(function() gui:Destroy() end)
	if env.FEUD_HELPER_KILL == kill then env.FEUD_HELPER_KILL = nil end
end
env.FEUD_HELPER_KILL = kill

local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
local W = math.clamp(math.floor(vp.X - 20), 240, 300)
local H = math.clamp(math.floor(vp.Y - 50), 260, 440)

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(W, H)
main.Position = UDim2.fromOffset(10, 30)
main.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
corner(main, 10)

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 30)
header.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
header.BorderSizePixel = 0
header.Parent = main
corner(header, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -100, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🎯 Feud Helper v3"
title.TextColor3 = Color3.fromRGB(235, 235, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -32)
content.Position = UDim2.new(0, 0, 0, 32)
content.BackgroundTransparency = 1
content.Parent = main

local function hdrBtn(x, col, text)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(26, 22)
	b.Position = UDim2.new(1, x, 0, 4)
	b.BackgroundColor3 = col
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.Parent = header
	corner(b, 5)
	return b
end
local minBtn = hdrBtn(-62, Color3.fromRGB(190, 140, 40), "—")
local closeBtn = hdrBtn(-32, Color3.fromRGB(170, 55, 55), "X")
local autoBtn = hdrBtn(-92, Color3.fromRGB(40, 130, 76), "⚡")
closeBtn.MouseButton1Click:Connect(kill)
minBtn.MouseButton1Click:Connect(function()
	content.Visible = not content.Visible
	main.Size = UDim2.fromOffset(W, content.Visible and H or 32)
end)

local function clampPos(x, y)
	local c = workspace.CurrentCamera
	local v = c and c.ViewportSize or Vector2.new(800, 400)
	return math.clamp(x, -W + 80, v.X - 80), math.clamp(y, 0, v.Y - 36)
end

local drag = nil
header.InputBegan:Connect(function(i)
	if isPress(i) then
		drag = { i = i, s = i.Position, x = main.Position.X.Offset, y = main.Position.Y.Offset }
	end
end)
track(UIS.InputChanged:Connect(function(i)
	if not drag then return end
	local di = drag.i
	local ok = (di.UserInputType == Enum.UserInputType.Touch and i == di)
		or (di.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)
	if ok then
		local d = i.Position - drag.s
		local nx, ny = clampPos(drag.x + d.X, drag.y + d.Y)
		main.Position = UDim2.fromOffset(nx, ny)
	end
end))
track(UIS.InputEnded:Connect(function(i)
	if drag and (i == drag.i or (drag.i.UserInputType == Enum.UserInputType.MouseButton1
		and i.UserInputType == Enum.UserInputType.MouseButton1)) then
		drag = nil
	end
end))
track(UIS.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard and not UIS:GetFocusedTextBox()
		and input.KeyCode == Enum.KeyCode.RightShift then
		main.Visible = not main.Visible
	end
end))

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -12, 0, 34)
box.Position = UDim2.new(0, 6, 0, 6)
box.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
box.BorderSizePixel = 0
box.Text = ""
box.PlaceholderText = "Type to auto-search... (e.g. kitchen)"
box.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
box.ClearTextOnFocus = false
box.TextColor3 = Color3.fromRGB(235, 235, 245)
box.Font = Enum.Font.Gotham
box.TextSize = 12
box.TextXAlignment = Enum.TextXAlignment.Left
box.Parent = content
corner(box, 6)
do
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.Parent = box
end

local row = Instance.new("Frame")
row.Size = UDim2.new(1, -12, 0, 30)
row.Position = UDim2.new(0, 6, 0, 46)
row.BackgroundTransparency = 1
row.Parent = content
do
	local lay = Instance.new("UIListLayout")
	lay.FillDirection = Enum.FillDirection.Horizontal
	lay.Padding = UDim.new(0, 4)
	lay.Parent = row
end

local function rowBtn(text, w, col)
	local S, n = 2.3, 2
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(w / S, -math.floor(4 * (n - 1) * w / S + 0.5), 1, 0)
	b.BackgroundColor3 = col
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.Parent = row
	corner(b, 6)
	return b
end
local nextBtn = rowBtn("التالي ▶", 1.3, Color3.fromRGB(58, 84, 128))
local clearBtn = rowBtn("مسح", 1, Color3.fromRGB(100, 70, 70))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -12, 0, 30)
status.Position = UDim2.new(0, 6, 0, 80)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(160, 200, 255)
status.Font = Enum.Font.GothamBold
status.TextSize = 11
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
status.Text = "الوضع التلقائي يعمل ⚡ بانتظار ظهور السؤال..."
status.Parent = content

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -12, 1, -140)
list.Position = UDim2.new(0, 6, 0, 114)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.Parent = content
do
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 4)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = list
end

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -12, 0, 18)
hint.Position = UDim2.new(0, 6, 1, -22)
hint.BackgroundTransparency = 1
hint.Text = "اضغط على أي إجابة لنسخها • بحث تلقائي نشط"
hint.TextColor3 = Color3.fromRGB(120, 120, 135)
hint.Font = Enum.Font.Gotham
hint.TextSize = 10
hint.TextTruncate = Enum.TextTruncate.AtEnd
hint.Parent = content

local RANKC = {
	Color3.fromRGB(30, 140, 90), Color3.fromRGB(40, 130, 95), Color3.fromRGB(50, 120, 100),
	Color3.fromRGB(55, 108, 105), Color3.fromRGB(58, 98, 110), Color3.fromRGB(60, 88, 115),
	Color3.fromRGB(62, 80, 118), Color3.fromRGB(64, 72, 120),
}
local rows, rowAns = {}, {}
for r = 1, 8 do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 32)
	b.LayoutOrder = r
	b.BackgroundColor3 = RANKC[r]
	b.BorderSizePixel = 0
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Visible = false
	b.Text = ""
	b.Parent = list
	corner(b, 6)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.Parent = b
	b.MouseButton1Click:Connect(function()
		local a = rowAns[r]
		if not a then return end
		local clip = setclipboard or toclipboard
		if clip and pcall(clip, a) then
			status.Text = "تم نسخ: " .. a
		else
			status.Text = "النسخ غير متاح، اكتب: " .. a
		end
	end)
	rows[r] = b
end

--=========================================================
-- 6) ربط الأزرار + البحث التلقائي
--=========================================================
local matches, mi = {}, 1
local searchToken = 0
local lastSearched = nil

local function render()
	local m = matches[mi]
	for r = 1, 8 do
		local a = m and m.e.ans[r]
		rowAns[r] = a
		rows[r].Visible = a ~= nil
		if a then rows[r].Text = string.format("%d.  %s", r, a) end
	end
	list.CanvasPosition = Vector2.new(0, 0)
	if m then
		status.Text = ("الموضوع: %s  (%d/%d)"):format(m.e.title, mi, #matches)
	end
end

local function doSearch(text)
	text = text or box.Text
	lastSearched = text
	if text:gsub("%s", "") == "" then
		matches, mi = {}, 1
		render()
		status.Text = "اكتب للبحث التلقائي..."
		return
	end
	matches, mi = search(text), 1
	if #matches == 0 then
		render()
		status.Text = "ما لقيت هذا السؤال. جرّب كلمة أبسط مثل: kitchen / fruit / animal"
		return
	end
	render()
end

track(box:GetPropertyChangedSignal("Text"):Connect(function()
	searchToken = searchToken + 1
	local currentToken = searchToken
	local currentText = box.Text
	task.delay(0.15, function()
		if alive and searchToken == currentToken and currentText ~= lastSearched then
			doSearch(currentText)
		end
	end)
end))

nextBtn.MouseButton1Click:Connect(function()
	if #matches > 1 then
		mi = mi % #matches + 1
		render()
	end
end)
clearBtn.MouseButton1Click:Connect(function()
	searchToken = searchToken + 1
	box.Text = ""
	matches, mi = {}, 1
	lastSearched = ""
	render()
	status.Text = "اكتب للبحث التلقائي..."
end)

--=========================================================
-- 7) الوضع التلقائي ⚡
--=========================================================
local autoOn = true
local lastQ = nil

local function stripTags(s)
	return (tostring(s):gsub("<[^>]+>", ""))
end

local Q_STARTS = { "^name ", "^what ", "^which ", "^who ", "^how ", "^tell ", "^something ", "^things ", "^give " }
local function looksLikeQuestion(t)
	local l = t:lower()
	if l:find("?", 1, true) then return true end
	for _, p in ipairs(Q_STARTS) do
		if l:find(p) then return true end
	end
	return false
end

local function isShown(d, pg)
	if not d.Visible or d.TextTransparency > 0.95 then return false end
	local p = d.Parent
	while p and p ~= pg do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("ScreenGui") and not p.Enabled then return false end
		p = p.Parent
	end
	return true
end

local function findQuestion()
	local pg = LP:FindFirstChildOfClass("PlayerGui")
	if not pg then return nil end
	local best, bestScore, bestObj = nil, -1, nil
	local n = 0
	for _, d in ipairs(pg:GetDescendants()) do
		n = n + 1
		if n % 500 == 0 then task.wait() end
		if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d:IsDescendantOf(gui) then
			local raw = d.Text
			if #raw >= 10 and #raw <= 300 then
				local t = stripTags(raw):gsub("%s+", " ")
				t = t:match("^%s*(.-)%s*$")
				if #t >= 10 and #t <= 140 and looksLikeQuestion(t) and isShown(d, pg) then
					local m = search(t)
					local sc = (m[1] and m[1].sc or 0)
						+ (t:find("?", 1, true) and 5 or 0) + math.min(#t, 60) / 60
					if sc > bestScore then best, bestScore, bestObj = t, sc, d end
				end
			end
		end
	end
	return best, bestObj
end

task.spawn(function()
	while alive do
		task.wait(1)
		if autoOn and alive and not box:IsFocused() then
			local ok, q, obj = pcall(findQuestion)
			if ok and q then
				if q ~= lastQ then
					lastQ = q
					box.Text = q
					doSearch(q)
					if #matches == 0 then
						status.Text = "قرأت السؤال لكن ما لقيت موضوعه. اكتبه بشكل أبسط"
					end
					local okP, path = pcall(function() return obj and obj:GetFullName() or "?" end)
					path = okP and path or "?"
					hint.Text = "المصدر: ..." .. path:sub(-30) .. " • اضغط لنسخ الإجابة"
				end
			elseif ok then
				lastQ = nil
			end
		end
	end
end)

autoBtn.MouseButton1Click:Connect(function()
	autoOn = not autoOn
	autoBtn.BackgroundColor3 = autoOn and Color3.fromRGB(40, 130, 76) or Color3.fromRGB(90, 90, 100)
	status.Text = autoOn and "الوضع التلقائي يعمل ⚡" or "الوضع التلقائي متوقف (اكتب للبحث التلقائي)"
	if autoOn then lastQ = nil end
end)

print(("[FeudHelper] v3.0 ready | %d topics | %d confirmed questions | auto=%s"):format(#DB, #QLIST, tostring(autoOn)))
