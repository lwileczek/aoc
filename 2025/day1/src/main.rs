use std::fs::File;
use std::io::{BufRead, BufReader};
use std::str;

const STARTING_POINT: i64 = 50;
const MAX_VALUE: i64 = 100;

fn main() {
    let data = match read_file("data.txt") {
        Ok(data) => data,
        Err(_) => panic!("this didn't work"),
    };

    let s: Vec<&str> = data.iter().map(|s| s.as_str()).collect();

    let a0 = p1(&s);
    println!("Answer p1: {}", a0);
}

///Read a file and put each line as an entry into a vector
pub fn read_file(file_name: &str) -> Result<Vec<String>, std::io::Error> {
    let file = File::open(file_name)?;
    let reader = BufReader::new(file);
    let mut lines = reader.lines();
    let mut v: Vec<String> = Vec::new();

    while let Some(Ok(line)) = lines.next() {
        v.push(line);
    }

    Ok(v)
}

///Lines Values are in [-99,99] which fit in to i64 safely
fn parse_steps(s: &Vec<&str>) -> Vec<i64> {
    let nums: Vec<i64> = s
        .iter()
        .map(|line| {
            let mut direction = 1;
            if line.starts_with("L") {
                direction = -1;
            }

            let mut chars = line.chars();
            chars.next();
            let distance = chars.as_str();
            let i = match distance.parse::<i64>() {
                Ok(v) => v,
                Err(e) => {
                    print!("Cannot convert {}", line);
                    print!("{:?}", e);
                    panic!("Oops!");
                }
            };

            i * direction
        })
        .collect();

    nums
}

fn p1(data: &Vec<&str>) -> u64 {
    let steps = parse_steps(data);

    let mut count: u64 = 0;
    steps.iter().fold(STARTING_POINT, |pos, v| {
        // Keep in scale of [0, 99]
        let position = (pos + v).rem_euclid(MAX_VALUE);
        if position == 0 {
            count += 1;
        }

        position
    });

    return count
}

fn p2() {
    todo!();
}

#[cfg(test)]
mod test {
    use super::*;

    #[test]
    fn test_parse_ints() {
        let data: Vec<&str> = vec![
            "L68", "L30", "R48", "L5", "R60", "L55", "L1", "L99", "R14", "L82",
        ];
        let ans: Vec<i64> = vec![-68, -30, 48, -5, 60, -55, -1, -99, 14, -82];
        let n = parse_steps(&data);

        assert!(n.iter().eq(ans.iter()))
    }

    #[test]
    fn test_p1() {
        let data: Vec<&str> = vec![
            "L68", "L30", "R48", "L5", "R60", "L55", "L1", "L99", "R14", "L82",
        ];

        let x = p1(&data);
        assert_eq!(x, 3)
    }

    #[test]
    fn test_p2() {
        let val: i64 = -5;
        let base: i64 = 100;
        let v = val.rem_euclid(base);
        assert_eq!(v, 95)
    }
}
