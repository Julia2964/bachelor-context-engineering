package com.todotchi.backend.service;

import com.todotchi.backend.dto.ToDotchiDto;
import com.todotchi.backend.entity.Closet;
import com.todotchi.backend.entity.Shop;
import com.todotchi.backend.entity.ToDotchi;
import com.todotchi.backend.initializer.DataInitializer;
import com.todotchi.backend.repository.ClosetRepository;
import com.todotchi.backend.repository.ToDotchiRepository;
import org.springframework.stereotype.Service;

import javax.persistence.EntityNotFoundException;
import javax.transaction.Transactional;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.logging.Logger;

/**
 * Service class for managing ToDotchi entities and their behavior.
 * Provides business logic related to hunger, thirst and interactions.
 */
@Service
public class ToDotchiService {

    private final ToDotchiRepository toDotchiRepository;
    private final ClosetRepository closetRepository;
    private static final Logger logger = Logger.getLogger(ToDotchiService.class.getName());

    /**
     * Constructs a new ToDotchiService with the specified repository
     *
     * @param toDotchiRepository repository used to access ToDotchi data
     */
    public ToDotchiService(ToDotchiRepository toDotchiRepository, ClosetRepository closetRepository){
        this.toDotchiRepository = toDotchiRepository;
        this.closetRepository = closetRepository;
    }

    /**
     * Retrieve a ToDotchi by its ID
     *
     * @param id ID of TODotchi
     * @return found ToDotchi
     * @throws RuntimeException if no ToDotchi with the given ID is found
     */
    public ToDotchi getById(int id, String mail){
        return toDotchiRepository.findById(id).orElseThrow(() -> new RuntimeException("ToDotchi not found"));
    }


    /**
     * Calculates current hunger level of given ToDotchi based on the time elapsed since last meal
     * Hunger is capped at 5 and increased by 1 for every hour elapsed since last meal
     * IF last meal unknown, returns to maximum hunger
     *
     * @param toDotchi  ToDotchi to evaluate
     * @return current hunger level (0 to 5)
     */
    public int getCurrentHunger(ToDotchi toDotchi) {
        if (toDotchi.getLastMeal() == null) {return 0;}
        long hoursSinceLastMeal = Duration.between(toDotchi.getLastMeal(), LocalDateTime.now()).toHours();
        int hunger = 5 - (int) hoursSinceLastMeal;
        return Math.max(0, hunger);
    }

    /**
     * Calculates current thirst level of given ToDotchi based on the time elapsed since last drink
     * Hunger is capped at 5 and increased by 1 for every hour elapsed since last drink
     * IF last meal unknown, returns to maximum thirst
     *
     * @param toDotchi ToDotchi to evaluate
     * @return current thirst level (0 to 5)
     */
    public int getCurrentThirst(ToDotchi toDotchi) {
        if (toDotchi.getLastDrink() == null) {return 0;}
        long hoursSinceLastDrink = Duration.between(toDotchi.getLastDrink(), LocalDateTime.now()).toHours();
        int thirst = 5 - (int) hoursSinceLastDrink;
        return Math.max(0, thirst);
    }

    /**
     * Calculates current happiness level of given ToDotchi based on the time elapsed since last fun activity.
     * Happiness is capped at 5 (max happiness) and decreases by 1 for every hour elapsed since last time had fun.
     * If last time had fun is unknown (null), returns maximum happiness (5).
     *
     * @param toDotchi ToDotchi to evaluate
     * @return current happiness level (0 to 5), where 5 means very happy and 0 means unhappy
     */
    public int getCurrentHappiness(ToDotchi toDotchi) {
        if (toDotchi.getLastFun() == null) {return 0;}
        long hoursSinceLastFun = Duration.between(toDotchi.getLastFun(), LocalDateTime.now()).toHours();
        int happiness = 5 - (int) hoursSinceLastFun;
        return Math.max(0, happiness);
    }


    /**
     * Calculates current smartness level of given ToDotchi based on the time elapsed since time studying
     * Smartness is capped at 5 and increased by 1 for every hour elapsed since last time studied
     * IF last time studied unknown, returns to maximum smartness
     *
     * @param toDotchi ToDotchi to evaluate
     * @return current smartness level (0 to 5)
     */
    public int getCurrentSmartness(ToDotchi toDotchi){
        if (toDotchi.getLastLearn() == null){return 0;}
        long hoursSinceLastLearn = Duration.between(toDotchi.getLastLearn(), LocalDateTime.now()).toHours();
        int smartness = 5 - (int) hoursSinceLastLearn;
        return Math.max(0, smartness);
    }

    /**
     * Calculates current sport level of given ToDotchi based on the time elapsed since last sport activity.
     * Sport is capped at 5 and increased by 1 for every hour elapsed since last sport activity
     * IF last sport activity unknown, returns to maximum sport level
     *
     * @param toDotchi ToDotchi to evaluate
     * @return current sport level (0 to 5)
     */
    public int getCurrentSport(ToDotchi toDotchi){
        if (toDotchi.getLastSport() == null){return 5;}
        long hoursSinceLastSport = Duration.between(toDotchi.getLastSport(), LocalDateTime.now()).toHours();
        int sport = 5 - (int) hoursSinceLastSport;
        return Math.max(0, sport);
    }

    /**
     * Feeds the ToDotchi by updating its last meal time to the current time and saving it
     *
     * @param toDotchi ToDotchi to feed
     */
    public void feed(Shop item, ToDotchi toDotchi) {
        logger.info("Feeding ToDotchi " + toDotchi.getId() + " with item: " + item);

        if (getCurrentHunger(toDotchi) >= 5) {
            throw new IllegalArgumentException("To-Dotchi is not hungry.");
        } else {
            if (toDotchi.getCoins() < item.getPrice()) {
                throw new IllegalArgumentException("Not enough coins to buy");
            } else {
                logger.info("Feeding ToDotchi: coins before: " + toDotchi.getCoins() + ", item price: " + item.getPrice() + ", hunger before: " + getCurrentHunger(toDotchi));
                toDotchi.setCoins(toDotchi.getCoins() - item.getPrice());

                toDotchi.setLastMeal(LocalDateTime.now());
                toDotchi.setHunger(getCurrentHunger(toDotchi) + 1);
                toDotchiRepository.save(toDotchi);
                logger.info("Feeding successful, coins after: " + toDotchi.getCoins() + ", hunger after: " + getCurrentHunger(toDotchi));
            }
        }
    }

    /**
     * Gives a drink to the ToDotchi by updating its last drink time to the current time and saving it
     *
     * @param toDotchi ToDotchi to give drink
     */
    public void drink(Shop item, ToDotchi toDotchi) {
        logger.info("Drinking ToDotchi " + toDotchi.getId() + " with item: " + item);

        if (getCurrentThirst(toDotchi) >= 5) {
            throw new IllegalArgumentException("To-Dotchi is not thirsty.");
        } else {
            if (toDotchi.getCoins() < item.getPrice()) {
                throw new IllegalArgumentException("Not enough coins to buy");
            } else {
                logger.info("Drinking ToDotchi: coins before: " + toDotchi.getCoins() + ", item price: " + item.getPrice());
                toDotchi.setCoins(toDotchi.getCoins() - item.getPrice());

                toDotchi.setLastDrink(LocalDateTime.now());
                toDotchi.setThirst(getCurrentThirst(toDotchi) + 1);
                toDotchiRepository.save(toDotchi);
                logger.info("Drinking successful, coins after: " + toDotchi.getCoins());
            }
        }
    }



    /**
     * Gives a happiness to the ToDotchi by updating its last time had fun to the current time and saving it
     *
     * @param toDotchi ToDotchi to give happiness
     */
    public void fun(Shop item, ToDotchi toDotchi) {
        logger.info("Playing with ToDotchi " + toDotchi.getId() + " using item: " + item);

        if (getCurrentHappiness(toDotchi) >= 5) {
            throw new IllegalArgumentException("To-Dotchi is already very happy.");
        } else {
            if (toDotchi.getCoins() < item.getPrice()) {
                throw new IllegalArgumentException("Not enough coins to buy");
            } else {
                logger.info("Playing with ToDotchi: coins before: " + toDotchi.getCoins() + ", item price: " + item.getPrice());
                toDotchi.setCoins(toDotchi.getCoins() - item.getPrice());

                toDotchi.setLastFun(LocalDateTime.now());
                toDotchi.setHappiness(getCurrentHappiness(toDotchi) + 1);
                toDotchiRepository.save(toDotchi);
                logger.info("Playing successful, coins after: " + toDotchi.getCoins());
            }
        }
    }


    /**
     * Gives smartness to the ToDotchi by updating its last time studied to the current time and saving it
     *
     * @param toDotchi ToDotchi to improve smartness
     */
    public void learn(Shop item, ToDotchi toDotchi) {
        logger.info("Learning with ToDotchi " + toDotchi.getId() + " using item: " + item);

        if (getCurrentSmartness(toDotchi) >= 5) {
            throw new IllegalArgumentException("To-Dotchi is already very smart.");
        } else {
            if (toDotchi.getCoins() < item.getPrice()) {
                throw new IllegalArgumentException("Not enough coins to buy");
            } else {
                logger.info("Learning with ToDotchi: coins before: " + toDotchi.getCoins() + ", item price: " + item.getPrice());
                toDotchi.setCoins(toDotchi.getCoins() - item.getPrice());

                toDotchi.setLastLearn(LocalDateTime.now());
                toDotchi.setSmartness(getCurrentSmartness(toDotchi) + 1);
                toDotchiRepository.save(toDotchi);
                logger.info("Learning successful, coins after: " + toDotchi.getCoins());
            }
        }
    }


    /**
     * Gives a sportyness to the ToDotchi by updating its last time doing sport to the current time and saving it
     *
     * @param toDotchi ToDotchi to give sportyness
     */
    public void sport(Shop item, ToDotchi toDotchi) {
        logger.info("Sport with ToDotchi " + toDotchi.getId() + " mit Item: " + item);

        if (getCurrentSport(toDotchi) >= 5) {
            throw new IllegalArgumentException("To-Dotchi is already very sporty.");
        } else {
            if (toDotchi.getCoins() < item.getPrice()) {
                throw new IllegalArgumentException("Not enough coins to buy");
            } else {
                logger.info("Sport with ToDotchi: coins before: " + toDotchi.getCoins() + ", Item price: " + item.getPrice());
                toDotchi.setCoins(toDotchi.getCoins() - item.getPrice());

                toDotchi.setLastSport(LocalDateTime.now());
                toDotchi.setSport(getCurrentSport(toDotchi) + 1);
                toDotchiRepository.save(toDotchi);
                logger.info("Sport successful, coins after: " + toDotchi.getCoins());
            }
        }
    }


    /**
     * If ToDotchi already exists, it will be updated. Otherwise, new record is created.
     *
     * @param toDotchi the ToDotchi entity to save
     * @return the saved ToDotchi with any generated fields
     */
    @Transactional
    public ToDotchi save(ToDotchi toDotchi) {
        return toDotchiRepository.save(toDotchi);
    }

    /**
     * Deletes a ToDotchi from the database.
     *
     * @param toDotchi the ToDotchi entity to delete
     */
    @Transactional
    public void delete(ToDotchi toDotchi) {
        toDotchiRepository.delete(toDotchi);
    }


    /**
     *
     * @param entity
     * @return
     */
    public ToDotchiDto toDto(ToDotchi entity) {
        ToDotchiDto dto = new ToDotchiDto(
                entity.getName(),
                entity.getHunger(),
                entity.getThirst(),
                entity.getHappiness(),
                entity.getSmartness(),
                entity.getSport(),
                entity.getOwner().getId(),
                entity.getCoins()
        );

        if (entity.getHat() != null) {
            dto.setHatId(entity.getHat().getId());
        }

        if (entity.getShirt() != null) {
            dto.setShirtId(entity.getShirt().getId());
        }

        if (entity.getTrousers() != null) {
            dto.setTrousersId(entity.getTrousers().getId());
        }

        return dto;
    }

    /**
     * updates worn clothes of todotchi
     * @param todotchiId outfit of todotchi with id ...
     * @param hatId id of specific hat
     * @param shirtId id of specific tshirt
     * @param trousersId id of specific trousers
     * @return saves new outfit for todotchi
     */
    public ToDotchi updateOutfit(int todotchiId, Integer hatId, Integer shirtId, Integer trousersId, String mail) {
        ToDotchi todotchi = getById(todotchiId, mail);

        if (hatId != null) {
            Closet hat = closetRepository.findById(hatId)
                    .orElseThrow(() -> new EntityNotFoundException("Hat not found"));
            todotchi.setHat(hat);
        } else {
            todotchi.setHat(null);
        }

        if (shirtId != null) {
            Closet shirt = closetRepository.findById(shirtId)
                    .orElseThrow(() -> new EntityNotFoundException("Shirt not found"));
            todotchi.setShirt(shirt);
        } else {
            todotchi.setShirt(null);
        }

        if (trousersId != null) {
            Closet trousers = closetRepository.findById(trousersId)
                    .orElseThrow(() -> new EntityNotFoundException("Trousers not found"));
            todotchi.setTrousers(trousers);
        } else {
            todotchi.setTrousers(null);
        }

        return toDotchiRepository.save(todotchi);
    }
}

